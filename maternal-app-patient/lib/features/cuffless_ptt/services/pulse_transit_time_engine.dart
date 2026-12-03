import 'dart:async';
import 'dart:math' as math;

import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/features/digital_twin/services/personal_baseline_engine.dart';
import 'package:chiguru_shared/chiguru_shared.dart';

/// Beat-to-beat Pulse Transit Time (PTT) & Bramwell-Hill / Moens-Korteweg
/// cuffless blood pressure estimation engine.
class PulseTransitTimeEngine {
  static final PulseTransitTimeEngine instance = PulseTransitTimeEngine._();
  PulseTransitTimeEngine._();

  // Patient calibration state (defaults to normotensive baseline)
  double _calibratedSbp = 116.0;
  double _calibratedDbp = 75.0;
  double _calibratedPttMs = 225.0;
  String _calibrationSource = 'baseline_init';

  // Bramwell-Hill logarithmic slope (mmHg per unit ln(PTT))
  static const double _slopeA = 36.0;
  static const double _arterialPathMeters = 0.75; // Heart-to-fingertip proxy

  double get calibratedSbp => _calibratedSbp;
  double get calibratedDbp => _calibratedDbp;
  double get calibratedPttMs => _calibratedPttMs;
  String get calibrationSource => _calibrationSource;

  /// Calibrates the logarithmic PTT->BP curve against an oscillometric cuff reading.
  void calibrateFromCuff({
    required double cuffSystolicBp,
    required double cuffDiastolicBp,
    required double measuredPttMs,
    String source = 'oscillometric_cuff',
  }) {
    _calibratedSbp = cuffSystolicBp.clamp(80.0, 200.0);
    _calibratedDbp = cuffDiastolicBp.clamp(45.0, 130.0);
    _calibratedPttMs = measuredPttMs.clamp(110.0, 380.0);
    _calibrationSource = source;
  }

  /// Auto-loads the patient's latest cuff BP from [PersonalBaselineEngine] if available.
  Future<void> calibrateFromPersonalBaseline(String patientId) async {
    final readings =
        await PersonalBaselineEngine.instance.loadLast7DaysReadings(patientId);
    final cuffReadings =
        readings.where((r) => r.source != 'cuffless_ptt').toList();
    if (cuffReadings.isNotEmpty) {
      final latest = cuffReadings.last;
      _calibratedSbp = latest.systolicBp;
      _calibratedDbp = latest.diastolicBp;
      _calibrationSource = 'personal_baseline_cuff';
    }
  }

  /// Generates a 4-second 250 Hz paired ECG + PPG waveform with exact [targetPttMs].
  static (List<double> ecg, List<double> ppg) generateSimulatedEcgPpgPair({
    double targetPttMs = 220.0,
    double hrBpm = 78.0,
    double sampleRateHz = 250.0,
  }) {
    const durationSec = 4;
    final len = (durationSec * sampleRateHz).round();
    final ecg = List<double>.filled(len, 0.0);
    final ppg = List<double>.filled(len, 0.0);
    final periodSamples = (sampleRateHz * 60.0 / hrBpm).round();
    final pttSamples = (targetPttMs * sampleRateHz / 1000.0).round();

    for (int rIdx = 30; rIdx < len - pttSamples - 25; rIdx += periodSamples) {
      // Sharp R-peak on ECG
      for (int k = -4; k <= 4; k++) {
        ecg[rIdx + k] = 1.2 * math.exp(-(k * k) / 2.2);
      }
      // Delayed PPG systolic peak at rIdx + pttSamples
      final ppgPeakIdx = rIdx + pttSamples;
      for (int k = -18; k <= 32; k++) {
        final idx = ppgPeakIdx + k;
        if (idx >= 0 && idx < len) {
          ppg[idx] = 0.9 * math.exp(-(k * k) / 140.0);
        }
      }
    }
    return (ecg, ppg);
  }

  /// Detects ECG R-peaks and corresponding PPG systolic peaks to compute
  /// millisecond PTT, PWV, arterial stiffness, and cuffless SBP/DBP.
  CufflessPttReading computeReading({
    required List<double> ecgSamples,
    required List<double> ppgSamples,
    required String patientId,
    double sampleRateHz = 250.0,
  }) {
    final rPeaks = _detectRPeaks(ecgSamples, sampleRateHz);
    final pttList = <double>[];

    final minDelaySamples = (0.09 * sampleRateHz).round(); // 90 ms
    final maxDelaySamples = (0.42 * sampleRateHz).round(); // 420 ms

    for (final rIdx in rPeaks) {
      final searchStart = rIdx + minDelaySamples;
      final searchEnd = math.min(ppgSamples.length - 1, rIdx + maxDelaySamples);
      if (searchStart >= searchEnd) continue;

      int bestPpgIdx = searchStart;
      double bestVal = ppgSamples[searchStart];
      for (int j = searchStart + 1; j <= searchEnd; j++) {
        if (ppgSamples[j] > bestVal) {
          bestVal = ppgSamples[j];
          bestPpgIdx = j;
        }
      }
      final pttMs = ((bestPpgIdx - rIdx) / sampleRateHz) * 1000.0;
      if (pttMs >= 95.0 && pttMs <= 400.0) {
        pttList.add(pttMs);
      }
    }

    final pttMs = pttList.isEmpty
        ? _calibratedPttMs
        : pttList.reduce((a, b) => a + b) / pttList.length;

    final pwv = _arterialPathMeters / (pttMs / 1000.0);
    // Bramwell-Hill / Moens-Korteweg logarithmic model:
    // SBP = calibratedSbp + slopeA * ln(calibratedPtt / pttMs)
    final sbp =
        (_calibratedSbp + _slopeA * math.log(_calibratedPttMs / pttMs))
            .clamp(80.0, 200.0);
    final dbp =
        (_calibratedDbp + 0.58 * _slopeA * math.log(_calibratedPttMs / pttMs))
            .clamp(50.0, 130.0);
    final stiffnessIndex = (pwv / 6.0).clamp(0.5, 3.0);

    return CufflessPttReading(
      id: 'ptt_${DateTime.now().millisecondsSinceEpoch}',
      patientId: patientId,
      recordedByUserId: LocalAuthService.currentUserId,
      recordedAt: DateTime.now().toUtc(),
      pttMilliseconds: double.parse(pttMs.toStringAsFixed(1)),
      pulseWaveVelocityMs: double.parse(pwv.toStringAsFixed(2)),
      estimatedSystolicBp: double.parse(sbp.toStringAsFixed(0)),
      estimatedDiastolicBp: double.parse(dbp.toStringAsFixed(0)),
      arterialStiffnessIndex: double.parse(stiffnessIndex.toStringAsFixed(2)),
      calibrationSource: _calibrationSource,
    );
  }

  /// Syncs to Supabase (`cuffless_ptt_logs` + `vitals_logs`) and feeds
  /// [PersonalBaselineEngine] so Digital Twin tracks cuffless BP drift.
  Future<void> saveAndFeedDigitalTwin(CufflessPttReading reading) async {
    final vitals = VitalsReading(
      id: 'ptt_v_${reading.id}',
      patientId: reading.patientId,
      recordedByUserId: reading.recordedByUserId,
      gestationalWeek: 28.0,
      systolicBp: reading.estimatedSystolicBp,
      diastolicBp: reading.estimatedDiastolicBp,
      heartRate: 78.0,
      spO2: 98.0,
      temperature: 36.8,
      respiratoryRate: 16.0,
      bloodGlucose: 92.0,
      hemoglobin: 11.5,
      bodyWeight: 62.0,
      fetalHeartRate: 140.0,
      urineProtein: 0.0,
      riskScore: reading.estimatedSystolicBp >= 140 ? 60.0 : 12.0,
      isAnomaly: reading.estimatedSystolicBp >= 140,
      severity: reading.estimatedSystolicBp >= 140
          ? RiskSeverity.high
          : RiskSeverity.low,
      source: 'cuffless_ptt',
      recordedAt: reading.recordedAt,
    );
    await PersonalBaselineEngine.instance.cacheReading(vitals);
    unawaited(SupabaseClinicalSyncService.instance.syncCufflessPttReading(reading));
    unawaited(SupabaseClinicalSyncService.instance.syncVitalsReading(vitals));
  }

  List<int> _detectRPeaks(List<double> ecg, double sampleRateHz) {
    if (ecg.length < 10) return [];
    final maxVal = ecg.reduce(math.max);
    final thresh = maxVal * 0.6;
    final minDist = (0.35 * sampleRateHz).round();
    final peaks = <int>[];
    for (int i = 1; i < ecg.length - 1; i++) {
      if (ecg[i] > thresh && ecg[i] >= ecg[i - 1] && ecg[i] >= ecg[i + 1]) {
        if (peaks.isEmpty || (i - peaks.last) >= minDist) {
          peaks.add(i);
        }
      }
    }
    return peaks;
  }
}
