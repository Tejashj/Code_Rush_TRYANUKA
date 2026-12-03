import 'dart:async';
import 'dart:math' as math;

import 'package:chiguru_app_interface/core/platform/tflite_bridge.dart';
import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/medmesh_integration_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/foundation.dart';

/// Pre-Crash Postpartum Hemorrhage (PPH) Compensatory Reserve analyzer.
///
/// Fuses multi-channel `AD8232` ECG + `MAX30102` PPG waveforms (100 Hz, 10s)
/// to compute Shock Index (`HR / SBP`), PPG Perfusion Index, dicrotic notch
/// morphology, and `pph_shock_tcn.tflite` Compensatory Reserve (0-100).
class PphShockAnalyzerService {
  static final PphShockAnalyzerService instance = PphShockAnalyzerService._();
  PphShockAnalyzerService._();

  static const String _modelAsset = 'assets/ml/pph_shock_tcn.tflite';
  static const int windowLength = 1000; // 10s @ 100 Hz
  final TfliteBridge _tflite = TfliteBridge();
  bool _attemptedLoad = false;

  Future<void> _ensureModelLoaded() async {
    if (_attemptedLoad || !TfliteBridge.isSupported) return;
    _attemptedLoad = true;
    try {
      await _tflite.loadFromAsset(_modelAsset);
    } catch (e) {
      debugPrint('PphShockAnalyzerService: TFLite fallback active: $e');
    }
  }

  /// Generates a 10s @ 100Hz `[ecg, ppg]` dual-waveform pair for stage 0..3:
  /// 0 = stable, 1 = early_vasoconstriction, 2 = pre_crash_warning, 3 = critical_pph.
  static (List<double> ecg, List<double> ppg, double sbp)
      generateSimulatedDualWaveforms({
    required int stage,
    double sampleRateHz = 100.0,
  }) {
    final (hr, piAmp, notchAmp, sbp) = switch (stage.clamp(0, 3)) {
      0 => (78.0, 2.1, 0.42, 118.0),
      1 => (102.0, 1.15, 0.22, 112.0),
      2 => (120.0, 0.58, 0.06, 106.0), // SBP still > 100 while reserve drops < 35!
      _ => (142.0, 0.28, 0.0, 86.0),
    };

    final ecg = List<double>.filled(windowLength, 0.0);
    final ppg = List<double>.filled(windowLength, 0.0);
    final freq = hr / 60.0;

    for (int i = 0; i < windowLength; i++) {
      final t = i / sampleRateHz;
      final phase = (2 * math.pi * freq * t) % (2 * math.pi);
      ecg[i] = math.exp(-math.pow(math.sin(phase / 2.0), 2) / 0.015) * 1.2;
      final systolicPeak = math.exp(-math.pow(phase - 1.3, 2) / 0.14);
      final dicroticWave =
          notchAmp * math.exp(-math.pow(phase - 2.55, 2) / 0.16);
      ppg[i] = piAmp * (systolicPeak + dicroticWave);
    }
    return (ecg, ppg, sbp);
  }

  /// Evaluates paired ECG + PPG waveforms and systolic BP for occult PPH shock.
  Future<PphShockAssessment> assessDualWaveforms({
    required List<double> ecgSamples,
    required List<double> ppgSamples,
    required double systolicBp,
    String? patientId,
    double sampleRateHz = 100.0,
    bool autoEscalateUrgent = true,
  }) async {
    await _ensureModelLoaded();

    final ecg = _resample(ecgSamples, windowLength);
    final ppg = _resample(ppgSamples, windowLength);

    final double hrBpm = _estimateHeartRateFromEcg(ecg, sampleRateHz);
    final double shockIndex = systolicBp > 0 ? hrBpm / systolicBp : 1.0;

    // PPG Perfusion Index (AC peak-to-peak / baseline DC proxy)
    final ppgMax = ppg.reduce(math.max);
    final ppgMin = ppg.reduce(math.min);
    final double pi = ((ppgMax - ppgMin) * 0.85).clamp(0.1, 4.0);
    final bool notchPresent = _detectDicroticNotch(ppg);

    double reserve = _physiologicalReserve(
      hrBpm: hrBpm,
      shockIndex: shockIndex,
      perfusionIndex: pi,
      notchPresent: notchPresent,
    );

    if (_tflite.isLoaded && TfliteBridge.isSupported) {
      try {
        final dual = List.generate(
          windowLength,
          (i) => [ecg[i], ppg[i]],
        );
        final inputTensor = [
          [dual],
        ];
        final output = [List<double>.filled(5, 0.0)];
        _tflite.run(inputTensor, output);
        final cnnReserve = (output[0][0] * 100.0).clamp(0.0, 100.0);
        reserve = 0.55 * cnnReserve + 0.45 * reserve;
      } catch (e) {
        debugPrint('PPH Shock TFLite run failed, using physiological fallback: $e');
      }
    }

    final PphRiskTier tier;
    final int etaMinutes;
    if (reserve < 20.0 || shockIndex >= 1.35) {
      tier = PphRiskTier.criticalPph;
      etaMinutes = 8;
    } else if (reserve < 35.0 || shockIndex >= 1.05 || !notchPresent) {
      tier = PphRiskTier.preCrashWarning;
      etaMinutes = 22;
    } else if (reserve < 65.0 || shockIndex >= 0.85) {
      tier = PphRiskTier.earlyVasoconstriction;
      etaMinutes = 55;
    } else {
      tier = PphRiskTier.stable;
      etaMinutes = 180;
    }

    final resolvedPatientId =
        patientId ?? LocalAuthService.effectivePatientId ?? 'local_patient';

    final assessment = PphShockAssessment(
      id: 'pph_${DateTime.now().millisecondsSinceEpoch}',
      patientId: resolvedPatientId,
      recordedByUserId: LocalAuthService.currentUserId,
      assessedAt: DateTime.now().toUtc(),
      heartRateBpm: double.parse(hrBpm.toStringAsFixed(1)),
      systolicBp: double.parse(systolicBp.toStringAsFixed(1)),
      shockIndex: double.parse(shockIndex.toStringAsFixed(2)),
      ppgPerfusionIndex: double.parse(pi.toStringAsFixed(2)),
      dicroticNotchPresent: notchPresent,
      compensatoryReserveScore: double.parse(reserve.toStringAsFixed(1)),
      riskTier: tier,
      estimatedMinutesToDecompensation: etaMinutes,
    );

    if (autoEscalateUrgent && tier.isUrgent) {
      unawaited(escalateUrgentPph(assessment));
    }

    return assessment;
  }

  /// Syncs to Supabase (`pph_shock_assessments`) and triggers P0 emergency
  /// alert requesting blood units + oxytocin readiness if urgent.
  Future<void> saveAndSync(PphShockAssessment assessment) async {
    unawaited(
        SupabaseClinicalSyncService.instance.syncPphShockAssessment(assessment));
    if (assessment.riskTier.isUrgent) {
      await escalateUrgentPph(assessment);
    }
  }

  Future<void> escalateUrgentPph(PphShockAssessment assessment) async {
    final packet = MedMeshEmergencyPacket(
      alertId: 'pph_p0_${assessment.id}',
      patientId: assessment.patientId,
      recordedByUserId: LocalAuthService.currentUserId,
      deviceId: 'pph_shock_tcn',
      alertType: 'PRE_CRASH_PPH_SHOCK',
      riskScore: (100.0 - assessment.compensatoryReserveScore).clamp(75.0, 99.0),
      severity: RiskSeverity.critical,
      priorityTier: 'P0',
      systolicBp: assessment.systolicBp,
      heartRate: assessment.heartRateBpm,
      notes:
          'PPH ${assessment.riskTier.displayLabel}: Reserve ${assessment.compensatoryReserveScore}%, SI=${assessment.shockIndex}, PI=${assessment.ppgPerfusionIndex}. Prepare O-neg blood units & oxytocin.',
      recordedAt: assessment.assessedAt,
    );
    unawaited(FirebaseSyncService.instance.broadcastLiveAlert(packet));
    unawaited(
      MedMeshIntegrationService.instance.sendOfflineSosAlert(
        alertType: 'PRE_CRASH_PPH_SHOCK',
        message: packet.notes,
      ),
    );
  }

  double _estimateHeartRateFromEcg(List<double> ecg, double sampleRateHz) {
    final maxVal = ecg.reduce(math.max);
    final thresh = maxVal * 0.65;
    final minDist = (sampleRateHz * 0.35).round();
    final peaks = <int>[];
    for (int i = 1; i < ecg.length - 1; i++) {
      if (ecg[i] > thresh && ecg[i] >= ecg[i - 1] && ecg[i] >= ecg[i + 1]) {
        if (peaks.isEmpty || (i - peaks.last) >= minDist) {
          peaks.add(i);
        }
      }
    }
    if (peaks.length < 2) return 82.0;
    final avgSamples = (peaks.last - peaks.first) / (peaks.length - 1);
    return (sampleRateHz * 60.0 / avgSamples).clamp(50.0, 175.0);
  }

  bool _detectDicroticNotch(List<double> ppg) {
    final maxVal = ppg.reduce(math.max);
    if (maxVal < 0.35) return false;
    int localMinima = 0;
    for (int i = 2; i < ppg.length - 2; i++) {
      if (ppg[i] > maxVal * 0.05 &&
          ppg[i] < ppg[i - 1] &&
          ppg[i] < ppg[i + 1]) {
        localMinima++;
      }
    }
    return localMinima >= 4;
  }

  double _physiologicalReserve({
    required double hrBpm,
    required double shockIndex,
    required double perfusionIndex,
    required bool notchPresent,
  }) {
    double score = 96.0;
    score -= math.max(0.0, hrBpm - 82.0) * 0.85;
    score -= math.max(0.0, shockIndex - 0.72) * 52.0;
    if (perfusionIndex < 1.5) {
      score -= (1.5 - perfusionIndex) * 20.0;
    }
    if (!notchPresent) score -= 18.0;
    return score.clamp(4.0, 99.0);
  }

  static List<double> _resample(List<double> input, int targetLen) {
    if (input.isEmpty) return List<double>.filled(targetLen, 0.0);
    if (input.length == targetLen) return input;
    return List.generate(targetLen, (i) {
      final idx = ((i * (input.length - 1)) / (targetLen - 1)).round();
      return input[idx.clamp(0, input.length - 1)];
    });
  }
}
