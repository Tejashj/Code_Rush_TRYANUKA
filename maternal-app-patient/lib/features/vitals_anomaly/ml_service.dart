import 'dart:convert';
import 'package:chiguru_app_interface/core/platform/list_reshape.dart';
import 'package:chiguru_app_interface/services/ml/edge_ml_engine.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/services.dart';

/// Structured input for all 12 maternal vitals.
class VitalsInput {
  final double gestationalWeek;
  final double systolicBp;
  final double diastolicBp;
  final double heartRate;
  final double spO2;
  final double temperature;
  final double respiratoryRate;
  final double bloodGlucose;
  final double hemoglobin;
  final double bodyWeight;
  final double fetalHeartRate;
  final double urineProtein; // 0-3 ordinal scale

  const VitalsInput({
    required this.gestationalWeek,
    required this.systolicBp,
    required this.diastolicBp,
    required this.heartRate,
    required this.spO2,
    required this.temperature,
    required this.respiratoryRate,
    required this.bloodGlucose,
    required this.hemoglobin,
    required this.bodyWeight,
    required this.fetalHeartRate,
    required this.urineProtein,
  });

  List<double> toList() => [
        gestationalWeek,
        systolicBp,
        diastolicBp,
        heartRate,
        spO2,
        temperature,
        respiratoryRate,
        bloodGlucose,
        hemoglobin,
        bodyWeight,
        fetalHeartRate,
        urineProtein,
      ];
}

/// The result returned from a single ML inference run.
/// [riskScore] is strictly normalized to `0.0–100.0`.
class AnalysisResult {
  final bool isAnomaly;
  final double rawMse;

  /// Normalized 0.0–100.0 risk score (100 = most anomalous).
  final double riskScore;
  final String confidenceLevel;

  const AnalysisResult({
    required this.isAnomaly,
    required this.rawMse,
    required this.riskScore,
    required this.confidenceLevel,
  });

  RiskSeverity get severity => RiskSeverity.fromScore(riskScore);

  String get riskLevelLabel => severity.displayLabel;
}

class _ScalingParams {
  final List<double> min;
  final List<double> max;
  final double anomalyThreshold;

  const _ScalingParams({
    required this.min,
    required this.max,
    required this.anomalyThreshold,
  });

  factory _ScalingParams.fromJson(Map<String, dynamic> json) => _ScalingParams(
        min: List<double>.from(json['min'].map((x) => (x as num).toDouble())),
        max: List<double>.from(json['max'].map((x) => (x as num).toDouble())),
        anomalyThreshold: (json['anomaly_threshold'] as num).toDouble(),
      );
}

class MLService {
  static const _paramsAsset = 'assets/ml/scaling_params.json';
  static const _numFeatures = 12;

  _ScalingParams? _scaling;

  bool get isReady => _scaling != null;

  Future<void> init() async {
    await _loadScalingParams();
    await EdgeMlEngine.instance.warmUpVitalsEngine();
  }

  Future<void> _loadScalingParams() async {
    try {
      final raw = await rootBundle.loadString(_paramsAsset);
      _scaling =
          _ScalingParams.fromJson(json.decode(raw) as Map<String, dynamic>);
    } catch (e) {
      throw Exception('MLService: failed to load scaling params — $e');
    }
  }

  AnalysisResult analyzeVitals(VitalsInput vitals) {
    if (!isReady) {
      throw StateError(
          'MLService.init() must complete before calling analyzeVitals()');
    }

    final raw = vitals.toList();
    assert(raw.length == _numFeatures, 'Expected $_numFeatures features');

    final mins = _scaling!.min;
    final maxs = _scaling!.max;
    final normalised = List<double>.generate(_numFeatures, (i) {
      final range = (maxs[i] - mins[i]) == 0 ? 1.0 : (maxs[i] - mins[i]);
      return ((raw[i] - mins[i]) / range).clamp(0.0, 1.0);
    });

    final features16 = List<double>.generate(
      16,
      (i) => i < normalised.length ? normalised[i] : 0.0,
    );
    final mlPred =
        EdgeMlEngine.instance.predictVitalsAndFetalRiskSync(features16);

    double mse = 0.0;
    if (mlPred != null) {
      final anomaly = mlPred.vitalAnomalyScore.clamp(0.0, 1.0);
      final threshold = _scaling!.anomalyThreshold;
      // Map [0..1] anomaly score (> 0.50 = alert) onto MSE scale around threshold
      mse = anomaly > 0.50
          ? threshold * (1.0 + (anomaly - 0.50) * 2.0)
          : threshold * (anomaly * 1.9);
    } else {
      // Web / offline fallback heuristic distance from midpoint of normal scaling bounds
      for (int i = 0; i < _numFeatures; i++) {
        final dist = (normalised[i] - 0.5).abs();
        mse += dist * dist * 0.15;
      }
      mse /= _numFeatures;
    }

    final threshold = _scaling!.anomalyThreshold;
    final maxExpectedMse = threshold * 3.0;
    final riskScore = (mse / maxExpectedMse * 100.0).clamp(0.0, 100.0);

    final String confidence;
    if (mse < threshold * 0.5) {
      confidence = 'High';
    } else if (mse < threshold * 0.85) {
      confidence = 'Moderate';
    } else if (mse < threshold * 1.15) {
      confidence = 'Low';
    } else {
      confidence = 'High';
    }

    return AnalysisResult(
      isAnomaly: mse > threshold,
      rawMse: mse,
      riskScore: riskScore,
      confidenceLevel: confidence,
    );
  }

  void dispose() {
    // Cached inside EdgeMlEngine singleton.
  }
}
