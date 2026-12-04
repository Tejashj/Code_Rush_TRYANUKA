import 'dart:math' as math;

import 'package:chiguru_app_interface/features/cuffless_ptt/services/pulse_transit_time_engine.dart';
import 'package:chiguru_app_interface/features/monitoring/models/esp32_sensor_reading.dart';
import 'package:chiguru_app_interface/features/vitals_anomaly/ml_service.dart';
import 'package:chiguru_app_interface/services/ml/edge_ml_engine.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart';

typedef SensorDataModel = Esp32SensorReading;

enum ContractionPatternStatus {
  resting('Resting'),
  mildBraxtonHicks('Mild / Braxton-Hicks'),
  moderateLatent('Moderate / Latent'),
  strongActive('Strong / Active Contraction Pattern');

  const ContractionPatternStatus(this.label);
  final String label;
}

class KickImpulseEvent {
  const KickImpulseEvent({
    required this.timestamp,
    required this.sampleIndex,
    required this.pImpulseKick,
    required this.fsrLevel,
  });

  final DateTime timestamp;
  final int sampleIndex;
  final double pImpulseKick;
  final int fsrLevel;
}

/// App-side DSP + TFLite Kick & Labor Contraction telemetry engine fed by
/// `250 ms` (`4 Hz`) raw [Esp32SensorReading] packets.
class KickLaborTelemetryService {
  KickLaborTelemetryService({MLService? mlService})
      : _mlService = mlService ?? MLService();

  final MLService _mlService;

  static const int ringBufferSize = 24; // 6.0 s @ 4 Hz
  static const int maxTelemetryHistoryPoints = 1500; // ~6.25 min @ 4 Hz
  static const int maxEcgSpots = 60;

  final List<double> _deltaPBuffer = [];
  final List<double> _fsrNormBuffer = [];
  final List<double> _impulseDerivBuffer = [];
  final List<double> _ecgNormBuffer = [];
  final List<double> _ppgNormBuffer = [];

  final List<FlSpot> ecgSpots = [];
  final List<FlSpot> laborIntensitySpots = [];
  final List<KickImpulseEvent> impulseEvents = [];
  final List<DateTime> _contractionCompletionTimes = [];

  int _sampleIndex = 0;
  double _prevFsrNorm = 0.0;
  DateTime? _lastInferenceAt;
  DateTime? _lastImpulseAt;
  DateTime? _sessionStartedAt;
  bool _mlInitialized = false;

  // TFLite / DSP softmax probabilities
  double pBaseline = 1.0;
  double pImpulseKick = 0.0;
  double pContraction = 0.0;

  // Derived telemetry metrics
  double laborIntensityPct = 0.0;
  int sessionImpulseCount = 0;
  double contractionDurationSec = 0.0;
  double contractionFrequencyPer10Min = 0.0;
  double estimatedMontevideoUnits = 0.0;
  ContractionPatternStatus patternStatus = ContractionPatternStatus.resting;

  // Contraction episode tracking (>= 30% sustained >= 15s)
  DateTime? _activeContractionStart;
  double _activeContractionPeakPct = 0.0;
  double _sumPeakMontevideo = 0.0;

  // Optional vitals & cuffless PTT BP readout (valid ESP32 ECG + PPG only)
  double? aiRiskScore;
  String aiRiskLabel = 'Awaiting Valid ECG';
  double? cufflessSbpMmHg;
  double? cufflessDbpMmHg;
  String pttStatus = 'Connect ESP32 ECG + PPG sensors for cuffless PTT BP';

  List<double> get deltaPBuffer => List.unmodifiable(_deltaPBuffer);
  List<double> get fsrNormBuffer => List.unmodifiable(_fsrNormBuffer);
  List<double> get impulseDerivBuffer => List.unmodifiable(_impulseDerivBuffer);

  double get countToTenProgress => (sessionImpulseCount / 10.0).clamp(0.0, 1.0);

  /// Rolling 60-minute candidate kick impulse rate (events/hr).
  double impulseRatePerHour([DateTime? now]) {
    final ref = now ?? DateTime.now();
    final cutoff = ref.subtract(const Duration(minutes: 60));
    final recent =
        impulseEvents.where((e) => !e.timestamp.isBefore(cutoff)).length;
    if (_sessionStartedAt == null) return 0.0;
    final elapsedMin =
        math.max(1.0, ref.difference(_sessionStartedAt!).inSeconds / 60.0);
    if (elapsedMin >= 60.0) return recent.toDouble();
    return (recent / elapsedMin) * 60.0;
  }

  Future<void> init() async {
    if (_mlInitialized) return;
    try {
      await _mlService.init();
      _mlInitialized = true;
    } catch (e) {
      debugPrint('KickLaborTelemetryService ML init fallback: $e');
    }
  }

  /// Processes one 250 ms raw ESP32 packet through the 24-sample ring buffer,
  /// 500 ms TFLite inference cadence, and clinical telemetry derivation.
  Future<void> ingest(Esp32SensorReading reading) async {
    _sessionStartedAt ??= reading.receivedAt;
    final x = _sampleIndex.toDouble();
    _sampleIndex++;

    ecgSpots.add(FlSpot(x, reading.ecgSignal.toDouble()));
    if (ecgSpots.length > maxEcgSpots) {
      ecgSpots.removeAt(0);
    }

    final denom = math.max(1, 4095 - reading.fsrBaseline);
    final deltaP =
        (math.max(0, reading.fsrRaw - reading.fsrBaseline) / denom)
            .clamp(0.0, 1.0);
    final fsrNorm = (reading.fsrLevel / 100.0).clamp(0.0, 1.0);
    final deriv = (_deltaPBuffer.isEmpty) ? 0.0 : (fsrNorm - _prevFsrNorm);
    _prevFsrNorm = fsrNorm;

    _pushRing(_deltaPBuffer, deltaP);
    _pushRing(_fsrNormBuffer, fsrNorm);
    _pushRing(_impulseDerivBuffer, deriv);
    _pushRing(_ecgNormBuffer, (reading.ecgSignal / 512.0).clamp(-1.0, 1.0));
    _pushRing(_ppgNormBuffer, (reading.ppgSignal / 512.0).clamp(-1.0, 1.0));

    // Run TFLite inference on 500 ms cadence (or first full/ready tick)
    final shouldInfer = _lastInferenceAt == null ||
        reading.receivedAt.difference(_lastInferenceAt!).inMilliseconds >= 500;
    if (shouldInfer) {
      _lastInferenceAt = reading.receivedAt;
      await _updateProbabilities(reading);
    }

    // Derive Labor Contraction Intensity (0-100% TOCO-equivalent)
    if (!reading.fsrPressed) {
      laborIntensityPct = 0.0;
    } else {
      laborIntensityPct =
          (reading.fsrLevel * (0.35 + 0.65 * pContraction)).clamp(0.0, 100.0);
    }

    laborIntensitySpots.add(FlSpot(x, laborIntensityPct));
    if (laborIntensitySpots.length > maxTelemetryHistoryPoints) {
      laborIntensitySpots.removeAt(0);
    }

    // Candidate Kick Impulse detection: fsr_pressed && p_impulse_kick > 0.65 with 1.5s debounce
    if (reading.fsrPressed && pImpulseKick > 0.65) {
      final canRegister = _lastImpulseAt == null ||
          reading.receivedAt.difference(_lastImpulseAt!).inMilliseconds >= 1500;
      if (canRegister) {
        _lastImpulseAt = reading.receivedAt;
        sessionImpulseCount++;
        impulseEvents.add(
          KickImpulseEvent(
            timestamp: reading.receivedAt,
            sampleIndex: _sampleIndex - 1,
            pImpulseKick: pImpulseKick,
            fsrLevel: reading.fsrLevel,
          ),
        );
      }
    }

    // Contraction episode tracking (>= 30% sustained >= 15s)
    _updateContractionEpisode(reading.receivedAt);

    // Maternal ECG-derived risk inference & ESP32-only cuffless PTT BP
    final leadOff =
        reading.leadOff || reading.loPlus != 0 || reading.loMinus != 0;
    if (!leadOff && reading.bpmValid && reading.bpm > 0) {
      _runVitalsInference(reading.bpm);
      if (reading.ppgValid && _ppgNormBuffer.length >= 8) {
        _updateCufflessPttBp();
      } else {
        cufflessSbpMmHg = null;
        cufflessDbpMmHg = null;
        pttStatus = 'Connect ESP32 ECG + PPG sensors for cuffless PTT BP';
      }
    } else if (leadOff) {
      aiRiskScore = null;
      aiRiskLabel = 'ECG Lead-Off';
      cufflessSbpMmHg = null;
      cufflessDbpMmHg = null;
      pttStatus = 'Connect ESP32 ECG + PPG sensors for cuffless PTT BP';
    } else {
      aiRiskScore = null;
      aiRiskLabel = 'Calibrating ECG BPM';
      cufflessSbpMmHg = null;
      cufflessDbpMmHg = null;
      pttStatus = 'Connect ESP32 ECG + PPG sensors for cuffless PTT BP';
    }
  }

  void _updateCufflessPttBp() {
    final ptt = PulseTransitTimeEngine.instance.computeReading(
      ecgSamples: _ecgNormBuffer,
      ppgSamples: _ppgNormBuffer,
      patientId: 'esp32_live',
    );
    cufflessSbpMmHg = ptt.estimatedSystolicBp;
    cufflessDbpMmHg = ptt.estimatedDiastolicBp;
    pttStatus =
        'ESP32 ECG + PPG synced (PTT ${ptt.pttMilliseconds.toStringAsFixed(0)} ms)';
  }

  void _pushRing(List<double> buf, double val) {
    buf.add(val);
    if (buf.length > ringBufferSize) {
      buf.removeAt(0);
    }
  }

  Future<void> _updateProbabilities(Esp32SensorReading reading) async {
    final pred = await EdgeMlEngine.instance.predictSensorTelemetry1d(
      ecgCh0: _ecgNormBuffer,
      ppgCh1: _ppgNormBuffer,
      fsrCh2: _deltaPBuffer,
    );
    if (pred != null && pred.classProbs.length >= 3) {
      pBaseline = pred.classProbs[0].clamp(0.0, 1.0);
      pImpulseKick = pred.classProbs[1].clamp(0.0, 1.0);
      pContraction = pred.classProbs[2].clamp(0.0, 1.0);
      if (pred.sbpMmHg > 0 &&
          pred.dbpMmHg > 0 &&
          !reading.leadOff &&
          reading.bpmValid &&
          reading.ppgValid) {
        cufflessSbpMmHg = pred.sbpMmHg;
        cufflessDbpMmHg = pred.dbpMmHg;
        pttStatus = 'ESP32 chiguru_sensor_telemetry_1d active';
      }
      return;
    }

    // Deterministic DSP softmax fallback when native TFLite is unavailable
    if (!reading.fsrPressed && reading.fsrLevel < 10) {
      pBaseline = 0.90;
      pImpulseKick = 0.05;
      pContraction = 0.05;
      return;
    }

    final recentMaxDeriv = _impulseDerivBuffer.isEmpty
        ? 0.0
        : _impulseDerivBuffer.map((v) => v.abs()).reduce(math.max);
    final recentActiveCount =
        _fsrNormBuffer.where((v) => v >= 0.20).length;

    // Sharp impulse vs sustained contraction plateau
    if (recentMaxDeriv >= 0.18 && recentActiveCount <= 8) {
      pBaseline = 0.12;
      pImpulseKick = 0.76;
      pContraction = 0.12;
    } else if (recentActiveCount >= 10) {
      pBaseline = 0.10;
      pImpulseKick = 0.12;
      pContraction = 0.78;
    } else {
      pBaseline = 0.45;
      pImpulseKick = 0.30;
      pContraction = 0.25;
    }
  }

  void _updateContractionEpisode(DateTime now) {
    if (laborIntensityPct >= 30.0) {
      _activeContractionStart ??= now;
      _activeContractionPeakPct =
          math.max(_activeContractionPeakPct, laborIntensityPct);
      contractionDurationSec =
          now.difference(_activeContractionStart!).inMilliseconds / 1000.0;
    } else if (_activeContractionStart != null) {
      final durSec =
          now.difference(_activeContractionStart!).inMilliseconds / 1000.0;
      if (durSec >= 15.0) {
        _contractionCompletionTimes.add(now);
        _sumPeakMontevideo += _activeContractionPeakPct;
      }
      _activeContractionStart = null;
      _activeContractionPeakPct = 0.0;
      contractionDurationSec = 0.0;
    }

    final tenMinCutoff = now.subtract(const Duration(minutes: 10));
    _contractionCompletionTimes
        .removeWhere((t) => t.isBefore(tenMinCutoff));
    contractionFrequencyPer10Min =
        _contractionCompletionTimes.length.toDouble();
    estimatedMontevideoUnits =
        _contractionCompletionTimes.isEmpty ? 0.0 : _sumPeakMontevideo;

    if (contractionFrequencyPer10Min >= 3 ||
        (laborIntensityPct >= 70.0 && contractionDurationSec >= 15.0)) {
      patternStatus = ContractionPatternStatus.strongActive;
    } else if (contractionFrequencyPer10Min >= 1 || laborIntensityPct >= 45.0) {
      patternStatus = ContractionPatternStatus.moderateLatent;
    } else if (laborIntensityPct >= 20.0) {
      patternStatus = ContractionPatternStatus.mildBraxtonHicks;
    } else {
      patternStatus = ContractionPatternStatus.resting;
    }
  }

  void _runVitalsInference(int bpm) {
    if (!_mlInitialized) return;
    try {
      final result = _mlService.analyzeVitals(
        VitalsInput(
          gestationalWeek: 32.0,
          systolicBp: 118.0,
          diastolicBp: 76.0,
          heartRate: bpm.toDouble(),
          spO2: 98.0,
          temperature: 37.0,
          respiratoryRate: 16.0,
          bloodGlucose: 90.0,
          hemoglobin: 11.8,
          bodyWeight: 66.0,
          fetalHeartRate: 140.0,
          urineProtein: 0.0,
        ),
      );
      aiRiskScore = result.riskScore.clamp(0.0, 100.0);
      aiRiskLabel = result.riskLevelLabel;
    } catch (_) {}
  }

  void resetSession() {
    _deltaPBuffer.clear();
    _fsrNormBuffer.clear();
    _impulseDerivBuffer.clear();
    _ecgNormBuffer.clear();
    _ppgNormBuffer.clear();
    ecgSpots.clear();
    laborIntensitySpots.clear();
    impulseEvents.clear();
    _contractionCompletionTimes.clear();
    _sampleIndex = 0;
    _prevFsrNorm = 0.0;
    _lastInferenceAt = null;
    _lastImpulseAt = null;
    _sessionStartedAt = null;
    pBaseline = 1.0;
    pImpulseKick = 0.0;
    pContraction = 0.0;
    laborIntensityPct = 0.0;
    sessionImpulseCount = 0;
    contractionDurationSec = 0.0;
    contractionFrequencyPer10Min = 0.0;
    estimatedMontevideoUnits = 0.0;
    patternStatus = ContractionPatternStatus.resting;
    _activeContractionStart = null;
    _activeContractionPeakPct = 0.0;
    _sumPeakMontevideo = 0.0;
    aiRiskScore = null;
    aiRiskLabel = 'Awaiting Valid ECG';
    cufflessSbpMmHg = null;
    cufflessDbpMmHg = null;
    pttStatus = 'Connect ESP32 ECG + PPG sensors for cuffless PTT BP';
  }
}
