import 'dart:async';
import 'dart:math' as math;

import 'package:chiguru_app_interface/core/platform/tflite_bridge.dart';
import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/features/digital_twin/domain/digital_twin_snapshot.dart';
import 'package:chiguru_app_interface/features/digital_twin/services/personal_baseline_engine.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/foundation.dart';

/// Multimodal Maternal-Fetal Digital Twin inference & sync service.
///
/// Uses `assets/ml/digital_twin_forecaster.tflite` via [TfliteBridge] on Android/iOS
/// and a deterministic masked-feature fallback on Flutter Web.
class DigitalTwinService {
  static final DigitalTwinService instance = DigitalTwinService._();
  DigitalTwinService._();

  static const String _modelAsset = 'assets/ml/digital_twin_forecaster.tflite';
  final TfliteBridge _tflite = TfliteBridge();
  bool _attemptedLoad = false;

  Future<void> _ensureModelLoaded() async {
    if (_attemptedLoad || !TfliteBridge.isSupported) return;
    _attemptedLoad = true;
    try {
      await _tflite.loadFromAsset(_modelAsset);
    } catch (e) {
      debugPrint('DigitalTwinService: TFLite load fallback active: $e');
    }
  }

  /// Runs a full Digital Twin assessment for [patientId] using last 7 days of
  /// vitals, optional override inputs (e.g. from interactive what-if or sensor stream),
  /// and external HR anomaly signal.
  Future<DigitalTwinAssessment> evaluatePatient({
    required String patientId,
    double? currentSystolic,
    double? currentDiastolic,
    double? spo2,
    double? temperatureC,
    double? weightKg,
    double? hrAnomalyScore,
    double? subjectiveScore,
    double? epdsScore,
    bool syncToCloud = true,
  }) async {
    await _ensureModelLoaded();

    final baselineEngine = PersonalBaselineEngine.instance;
    final readings = await baselineEngine.loadLast7DaysReadings(patientId);
    final latestReading = readings.isNotEmpty ? readings.last : null;

    final resolvedSys = currentSystolic ?? latestReading?.systolicBp;
    final resolvedDia = currentDiastolic ?? latestReading?.diastolicBp;
    final resolvedSpo2 = spo2 ?? latestReading?.spO2;
    final resolvedTemp = temperatureC ?? latestReading?.temperature;
    final resolvedWeight = weightKg ?? latestReading?.bodyWeight;
    final resolvedHrAnomaly = hrAnomalyScore ??
        await baselineEngine.fetchLatestHrAnomalyScore(patientId, readings);

    final baseline = baselineEngine.computeBaselineFromReadings(
      readings,
      currentSystolic: resolvedSys,
      currentDiastolic: resolvedDia,
      currentWeightKg: resolvedWeight,
    );

    final input = DigitalTwinInput(
      patientId: patientId,
      systolicBp: resolvedSys,
      diastolicBp: resolvedDia,
      spo2: resolvedSpo2,
      temperatureC: resolvedTemp,
      weightKg: resolvedWeight,
      hrAnomalyScore: resolvedHrAnomaly,
      subjectiveScore: subjectiveScore,
      epdsScore: epdsScore,
    );

    final vector = _buildFeatureVector(input, baseline);
    final (peRisk, ptRisk, usedTflite) = _runInference(vector, input, baseline);

    final factors = _buildContributingFactors(input, baseline);
    final trajectory = _build72hTrajectory(peRisk, ptRisk, baseline.bpDriftDelta);

    final forecast = DigitalTwinForecast(
      id: 'dt_${patientId}_${DateTime.now().millisecondsSinceEpoch}',
      patientId: patientId,
      recordedByUserId: LocalAuthService.currentUserId,
      computedAt: DateTime.now().toUtc(),
      preeclampsiaRisk72h: double.parse(peRisk.toStringAsFixed(1)),
      pretermRisk72h: double.parse(ptRisk.toStringAsFixed(1)),
      personalBpBaselineSystolic:
          double.parse(baseline.meanSystolic.toStringAsFixed(1)),
      personalBpBaselineDiastolic:
          double.parse(baseline.meanDiastolic.toStringAsFixed(1)),
      bpDriftDelta: double.parse(baseline.bpDriftDelta.toStringAsFixed(1)),
      activeModalityCount: input.activeModalityCount,
      totalModalityCount: 6,
      contributingFactors: factors,
      trajectoryPoints: trajectory,
    );

    if (syncToCloud) {
      unawaited(SupabaseClinicalSyncService.instance.syncDigitalTwinForecast(forecast));
      if (forecast.peakRisk72h >= 70.0) {
        unawaited(
          FirebaseSyncService.instance.broadcastLiveAlert(
            MedMeshEmergencyPacket(
              alertId: 'dt_alert_${forecast.id}',
              patientId: patientId,
              recordedByUserId: LocalAuthService.currentUserId,
              deviceId: 'digital_twin_forecaster',
              alertType: forecast.preeclampsiaRisk72h >= forecast.pretermRisk72h
                  ? 'DIGITAL_TWIN_PREECLAMPSIA_72H'
                  : 'DIGITAL_TWIN_PRETERM_72H',
              riskScore: forecast.peakRisk72h,
              severity: RiskSeverity.fromScore(forecast.peakRisk72h),
              priorityTier: forecast.peakRisk72h >= 80.0 ? 'P0' : 'P1',
              systolicBp: resolvedSys,
              diastolicBp: resolvedDia,
              spo2: resolvedSpo2,
              temperature: resolvedTemp,
              notes: factors.join('; '),
              recordedAt: forecast.computedAt,
            ),
          ),
        );
      }
    }

    return DigitalTwinAssessment(
      forecast: forecast,
      baseline: baseline,
      input: input,
      usedNativeTflite: usedTflite,
    );
  }

  List<double> _buildFeatureVector(
    DigitalTwinInput input,
    RollingVitalsBaseline baseline,
  ) {
    final normSys = input.hasBp
        ? ((input.systolicBp! - 70.0) / 130.0).clamp(0.0, 1.0)
        : (115.0 - 70.0) / 130.0;
    final normDia = input.hasBp
        ? ((input.diastolicBp! - 40.0) / 90.0).clamp(0.0, 1.0)
        : (75.0 - 40.0) / 90.0;
    final normDrift = input.hasBp
        ? ((baseline.bpDriftDelta + 20.0) / 60.0).clamp(0.0, 1.0)
        : (0.0 + 20.0) / 60.0;
    final normSpo2 = input.hasSpo2
        ? ((input.spo2! - 80.0) / 20.0).clamp(0.0, 1.0)
        : (98.0 - 80.0) / 20.0;
    final normTemp = input.hasTemp
        ? ((input.temperatureC! - 35.0) / 6.0).clamp(0.0, 1.0)
        : (36.7 - 35.0) / 6.0;
    final normWeight = input.hasWeight
        ? ((baseline.weightDelta7dKg + 2.0) / 7.0).clamp(0.0, 1.0)
        : (0.3 + 2.0) / 7.0;
    final normHr = input.hasHrAnomaly ? input.hrAnomalyScore!.clamp(0.0, 1.0) : 0.1;
    final normSubj = input.hasSubjective ? input.subjectiveScore!.clamp(0.0, 1.0) : 0.1;
    final normEpds = input.hasEpds ? (input.epdsScore! / 30.0).clamp(0.0, 1.0) : 0.2;

    return [
      normSys,
      normDia,
      normDrift,
      normSpo2,
      normTemp,
      normWeight,
      normHr,
      normSubj,
      normEpds,
      input.hasBp ? 1.0 : 0.0,
      input.hasSpo2 ? 1.0 : 0.0,
      input.hasTemp ? 1.0 : 0.0,
      input.hasWeight ? 1.0 : 0.0,
      input.hasHrAnomaly ? 1.0 : 0.0,
      input.hasSubjective ? 1.0 : 0.0,
      input.hasEpds ? 1.0 : 0.0,
    ];
  }

  (double, double, bool) _runInference(
    List<double> features,
    DigitalTwinInput input,
    RollingVitalsBaseline baseline,
  ) {
    if (_tflite.isLoaded && TfliteBridge.isSupported) {
      try {
        final output = [List<double>.filled(2, 0.0)];
        _tflite.run([features], output);
        final pe = (output[0][0] * 100.0).clamp(0.0, 100.0);
        final pt = (output[0][1] * 100.0).clamp(0.0, 100.0);
        return (pe, pt, true);
      } catch (e) {
        debugPrint('DigitalTwinService TFLite run failed, using fallback: $e');
      }
    }

    // Web / masked-feature deterministic fallback matching training calibration
    final sys = input.systolicBp ?? baseline.meanSystolic;
    final dia = input.diastolicBp ?? baseline.meanDiastolic;
    final spo2 = input.spo2 ?? 98.0;
    final temp = input.temperatureC ?? 36.7;
    final hr = input.hrAnomalyScore ?? 0.1;
    final subj = input.subjectiveScore ?? 0.1;
    final epds = input.epdsScore != null ? (input.epdsScore! / 30.0).clamp(0.0, 1.0) : 0.2;

    final peLogit = -3.1 +
        0.095 * math.max(0.0, baseline.bpDriftDelta - 8.0) +
        0.055 * math.max(0.0, sys - 130.0) +
        0.050 * math.max(0.0, dia - 85.0) +
        0.70 * math.max(0.0, baseline.weightDelta7dKg - 1.0) +
        2.35 * subj +
        0.65 * hr +
        0.18 * math.max(0.0, 95.0 - spo2);
    final ptLogit = -3.25 +
        2.15 * hr +
        1.35 * math.max(0.0, temp - 37.5) +
        1.65 * epds +
        1.45 * subj +
        0.04 * math.max(0.0, baseline.bpDriftDelta - 12.0) +
        0.16 * math.max(0.0, 95.0 - spo2);

    final pe = (100.0 / (1.0 + math.exp(-peLogit))).clamp(0.0, 100.0);
    final pt = (100.0 / (1.0 + math.exp(-ptLogit))).clamp(0.0, 100.0);
    return (pe, pt, false);
  }

  List<String> _buildContributingFactors(
    DigitalTwinInput input,
    RollingVitalsBaseline baseline,
  ) {
    final factors = <String>[];
    if (baseline.hasPersonalDriftAlert) {
      factors.add(
        'BP drift ${baseline.bpDriftDelta >= 0 ? '+' : ''}${baseline.bpDriftDelta.toStringAsFixed(0)} mmHg vs personal baseline (${baseline.meanSystolic.toStringAsFixed(0)}/${baseline.meanDiastolic.toStringAsFixed(0)})',
      );
    }
    if ((input.systolicBp ?? 0) >= 140 || (input.diastolicBp ?? 0) >= 90) {
      factors.add(
        'Elevated BP ${input.systolicBp!.toStringAsFixed(0)}/${input.diastolicBp!.toStringAsFixed(0)} mmHg',
      );
    }
    if ((input.hrAnomalyScore ?? 0) >= 0.5) {
      factors.add(
        'HR anomaly signal (${(input.hrAnomalyScore! * 100).toStringAsFixed(0)}%)',
      );
    }
    if ((input.subjectiveScore ?? 0) >= 0.45) {
      factors.add('Subjective preeclampsia / neuro-visual symptoms reported');
    }
    if ((input.spo2 ?? 100) < 95) {
      factors.add('Low SpO2 (${input.spo2!.toStringAsFixed(1)}%)');
    }
    if ((input.temperatureC ?? 36.7) >= 37.8) {
      factors.add('Elevated temperature (${input.temperatureC!.toStringAsFixed(1)}°C)');
    }
    if ((input.epdsScore ?? 0) >= 13) {
      factors.add('Elevated EPDS stress/depression score (${input.epdsScore!.toInt()})');
    }
    if (factors.isEmpty) {
      factors.add('Within personal 7-day physiological baseline');
    }
    return factors;
  }

  List<DigitalTwinTrajectoryPoint> _build72hTrajectory(
    double pe72,
    double pt72,
    double bpDrift,
  ) {
    const horizons = [0, 12, 24, 36, 48, 60, 72];
    final driftMomentum = bpDrift > 10 ? 0.14 : 0.06;
    return horizons.map((h) {
      final t = h / 72.0;
      final scale = (1.0 - driftMomentum) + driftMomentum * t;
      return DigitalTwinTrajectoryPoint(
        hoursAhead: h,
        preeclampsiaRisk: double.parse((pe72 * scale).clamp(0.0, 100.0).toStringAsFixed(1)),
        pretermRisk: double.parse((pt72 * (0.92 + 0.08 * t)).clamp(0.0, 100.0).toStringAsFixed(1)),
      );
    }).toList();
  }
}
