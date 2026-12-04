import 'dart:math' as math;

import 'package:chiguru_app_interface/core/platform/tflite_bridge.dart';
import 'package:flutter/foundation.dart';

class VitalsAndFetalRiskPrediction {
  const VitalsAndFetalRiskPrediction({
    required this.preeclampsiaRiskPercent,
    required this.pretermRiskPercent,
    required this.vitalAnomalyScore,
    required this.fetalTriageClassIndex,
    required this.fetalTriageProbs,
  });

  final double preeclampsiaRiskPercent;
  final double pretermRiskPercent;
  final double vitalAnomalyScore;
  final int fetalTriageClassIndex;
  final List<double> fetalTriageProbs;
}

class SensorTelemetry1dPrediction {
  const SensorTelemetry1dPrediction({
    required this.sbpMmHg,
    required this.dbpMmHg,
    required this.classIndex,
    required this.classProbs,
  });

  final double sbpMmHg;
  final double dbpMmHg;
  final int classIndex; // 0=Baseline, 1=ImpulseKick, 2=UterineContraction
  final List<double> classProbs;
}

class KickContractionPrediction {
  const KickContractionPrediction({
    required this.classIndex,
    required this.classProbs,
  });

  final int classIndex; // 0=Baseline, 1=ImpulseKick, 2=UterineContraction
  final List<double> classProbs;
}

/// Consolidated 3-model Edge ML singleton with XNNPACK acceleration and
/// safe fallback on Web/headless tests:
/// 1. `assets/ml/chiguru_sensor_telemetry_1d.tflite` (`[1, 1, 600, 3] -> [1, 5]`)
/// 2. `assets/ml/chiguru_maternal_twin_engine.tflite` (`[1, 16] -> [1, 6]`)
/// 3. `assets/ml/best_int8.tflite` (`[1, 320, 320, 3]`)
class EdgeMlEngine {
  EdgeMlEngine._();
  static final EdgeMlEngine instance = EdgeMlEngine._();

  static const String sensorTelemetry1dAsset =
      'assets/ml/chiguru_sensor_telemetry_1d.tflite';
  static const String maternalTwinEngineAsset =
      'assets/ml/chiguru_maternal_twin_engine.tflite';
  static const String mealYoloInt8Asset = 'assets/ml/best_int8.tflite';

  // Local fallback filenames while unified .tflite artifacts are swapped in
  static const String _twinFallbackAsset =
      'assets/ml/digital_twin_forecaster.tflite';
  static const String _sensorFallbackAsset =
      'assets/ml/kick_contraction_tcn.tflite';

  final TfliteBridge _twinBridge = TfliteBridge();
  final TfliteBridge _sensorBridge = TfliteBridge();
  final TfliteBridge _mealBridge = TfliteBridge();

  bool _twinAttempted = false;
  bool _sensorAttempted = false;
  bool _mealAttempted = false;

  Future<bool> _ensureTwinLoaded() async {
    if (_twinBridge.isLoaded) return true;
    if (_twinAttempted || !TfliteBridge.isSupported) return false;
    _twinAttempted = true;
    try {
      await _twinBridge.loadFromAsset(maternalTwinEngineAsset);
    } catch (e) {
      debugPrint('EdgeMlEngine twin primary missing, trying fallback: $e');
      try {
        await _twinBridge.loadFromAsset(_twinFallbackAsset);
      } catch (e2) {
        debugPrint('EdgeMlEngine twin fallback active: $e2');
      }
    }
    return _twinBridge.isLoaded;
  }

  Future<bool> _ensureSensorLoaded() async {
    if (_sensorBridge.isLoaded) return true;
    if (_sensorAttempted || !TfliteBridge.isSupported) return false;
    _sensorAttempted = true;
    try {
      await _sensorBridge.loadFromAsset(sensorTelemetry1dAsset);
    } catch (e) {
      debugPrint('EdgeMlEngine sensor 1D primary missing, trying fallback: $e');
      try {
        await _sensorBridge.loadFromAsset(_sensorFallbackAsset);
      } catch (e2) {
        debugPrint('EdgeMlEngine sensor 1D fallback active: $e2');
      }
    }
    return _sensorBridge.isLoaded;
  }

  Future<TfliteBridge?> getMealDetectorBridge() async {
    if (_mealBridge.isLoaded) return _mealBridge;
    if (_mealAttempted || !TfliteBridge.isSupported) return null;
    _mealAttempted = true;
    try {
      await _mealBridge.loadFromAsset(mealYoloInt8Asset);
    } catch (e) {
      debugPrint('EdgeMlEngine meal detector fallback active: $e');
    }
    return _mealBridge.isLoaded ? _mealBridge : null;
  }

  // ── 1. 72h Maternal Digital Twin & 4D Fetal Sync ([1, 16] -> [1, 6]) ────

  Future<bool> warmUpVitalsEngine() => _ensureTwinLoaded();

  VitalsAndFetalRiskPrediction? predictVitalsAndFetalRiskSync(
    List<double> features16,
  ) {
    if (!_twinBridge.isLoaded) return null;
    try {
      final padded = List<double>.generate(
        16,
        (i) => i < features16.length ? features16[i] : 0.0,
      );
      final outShape = _twinBridge.getOutputShape();
      final outLen = outShape.isNotEmpty ? outShape.last : 6;
      final output = [List<double>.filled(outLen, 0.0)];
      _twinBridge.run([padded], output);
      final raw = output.first;
      final pe = (raw[0].clamp(0.0, 1.0)) * 100.0;
      final pt =
          (raw.length > 1 ? raw[1].clamp(0.0, 1.0) : raw[0].clamp(0.0, 1.0)) *
              100.0;
      final anomaly = raw.length > 2 ? raw[2].clamp(0.0, 1.0) : (pe / 100.0);
      final triageProbs = raw.length >= 6
          ? _softmax(raw.sublist(3, 6))
          : <double>[
              pe < 35 ? 0.8 : 0.1,
              (pe >= 35 && pe < 65) ? 0.7 : 0.15,
              pe >= 65 ? 0.8 : 0.1,
            ];
      return VitalsAndFetalRiskPrediction(
        preeclampsiaRiskPercent: pe,
        pretermRiskPercent: pt,
        vitalAnomalyScore: anomaly,
        fetalTriageClassIndex: _argmax(triageProbs),
        fetalTriageProbs: triageProbs,
      );
    } catch (e) {
      debugPrint('EdgeMlEngine twin inference fallback: $e');
      return null;
    }
  }

  Future<VitalsAndFetalRiskPrediction?> predictVitalsAndFetalRisk(
    List<double> features16,
  ) async {
    if (!await _ensureTwinLoaded()) return null;
    return predictVitalsAndFetalRiskSync(features16);
  }

  // ── 2. ESP32 Cuffless PTT BP + Kick/Labor ([1, 1, 600, 3] -> [1, 5]) ────

  Future<SensorTelemetry1dPrediction?> predictSensorTelemetry1d({
    required List<double> ecgCh0,
    required List<double> ppgCh1,
    required List<double> fsrCh2,
  }) async {
    if (!await _ensureSensorLoaded()) return null;
    try {
      final inShape = _sensorBridge.getInputShape();
      final targetLen = (inShape.length >= 3 && inShape[inShape.length - 2] > 0)
          ? inShape[inShape.length - 2]
          : 600;

      double sampleAt(List<double> src, int i) {
        if (src.isEmpty) return 0.0;
        if (src.length == targetLen) return src[i];
        if (src.length == 1) return src.first;
        final pos = (i * (src.length - 1)) / (targetLen - 1);
        final lo = pos.floor();
        final hi = math.min(lo + 1, src.length - 1);
        final t = pos - lo;
        return src[lo] * (1.0 - t) + src[hi] * t;
      }

      final window = List<List<double>>.generate(
        targetLen,
        (i) => [
          sampleAt(ecgCh0, i),
          sampleAt(ppgCh1, i),
          sampleAt(fsrCh2, i),
        ],
      );
      final input = inShape.length == 4 ? [[window]] : [window];
      final outShape = _sensorBridge.getOutputShape();
      final outLen = outShape.isNotEmpty ? outShape.last : 5;
      final output = [List<double>.filled(outLen, 0.0)];
      _sensorBridge.run(input, output);
      final raw = output.first;

      if (raw.length >= 5) {
        final sbp = (raw[0].clamp(0.0, 1.0)) * 90.0 + 80.0;
        final dbp = (raw[1].clamp(0.0, 1.0)) * 60.0 + 50.0;
        final probs = _softmax(raw.sublist(2, 5));
        return SensorTelemetry1dPrediction(
          sbpMmHg: sbp,
          dbpMmHg: dbp,
          classIndex: _argmax(probs),
          classProbs: probs,
        );
      }

      final probs = _softmax(raw.take(3).toList());
      return SensorTelemetry1dPrediction(
        sbpMmHg: 0.0,
        dbpMmHg: 0.0,
        classIndex: _argmax(probs),
        classProbs: probs,
      );
    } catch (e) {
      debugPrint('EdgeMlEngine sensor 1D inference fallback: $e');
      return null;
    }
  }

  Future<KickContractionPrediction?> predictKickContraction(
    List<double> ch0,
    List<double> ch1, {
    List<double>? axisZ,
  }) async {
    final res = await predictSensorTelemetry1d(
      ecgCh0: ch0,
      ppgCh1: ch1,
      fsrCh2: axisZ ?? const <double>[],
    );
    if (res == null) return null;
    return KickContractionPrediction(
      classIndex: res.classIndex,
      classProbs: res.classProbs,
    );
  }

  static List<double> _softmax(List<double> logits) {
    if (logits.isEmpty) return const [];
    final maxVal = logits.reduce(math.max);
    final exps =
        logits.map((v) => math.exp((v - maxVal).clamp(-40.0, 40.0))).toList();
    final sum = exps.reduce((a, b) => a + b);
    if (sum <= 0) return List<double>.filled(logits.length, 1.0 / logits.length);
    return exps.map((e) => e / sum).toList();
  }

  static int _argmax(List<double> probs) {
    var bestIdx = 0;
    var bestVal = double.negativeInfinity;
    for (var i = 0; i < probs.length; i++) {
      if (probs[i] > bestVal) {
        bestVal = probs[i];
        bestIdx = i;
      }
    }
    return bestIdx;
  }
}
