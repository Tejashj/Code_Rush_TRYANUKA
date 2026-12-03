import 'dart:math' as math;
import '../database/schemas.dart';

/// Result object from the BP estimation algorithm.
class BPEstimation {
  final int estimatedSystolic;
  final int estimatedDiastolic;
  final BPRiskCategory risk;
  final double compositeScore; // 0.0 to 1.0
  final String urgencyMessage;
  final String urgencyEmoji;

  const BPEstimation({
    required this.estimatedSystolic,
    required this.estimatedDiastolic,
    required this.risk,
    required this.compositeScore,
    required this.urgencyMessage,
    required this.urgencyEmoji,
  });
}

/// Pure-Dart engine that computes an estimated blood pressure range
/// from subjective maternal vision disturbance inputs.
///
/// **DISCLAIMER**: This is NOT a medical diagnostic tool. It uses
/// clinically-inspired weightings to produce a subjective risk
/// indicator only. Always consult a healthcare professional.
class BPEstimationEngine {
  // --- Weights ---
  static const double _blurWeight = 0.30;
  static const double _scotomaWeight = 0.25;
  static const double _photopsiaWeight = 0.25;
  static const double _diplopiaWeight = 0.10;
  static const double _durationWeight = 0.10;

  // --- BP Range Constants ---
  static const int _minSystolic = 110;
  static const int _maxSystolic = 190;
  static const int _minDiastolic = 70;
  static const int _maxDiastolic = 125;

  /// Compute a [BPEstimation] from the given symptom inputs.
  ///
  /// All severity/intensity values are expected in the 0.0–1.0 range.
  /// [scotomaCount] ranges 0–5+. [onsetDurationMinutes] is in minutes.
  static BPEstimation estimate({
    required double blurSeverity,
    required bool hasScotoma,
    required int scotomaCount,
    required double photopsiaIntensity,
    required bool diplopiaPresent,
    required int onsetDurationMinutes,
  }) {
    // --- Normalize Inputs ---
    final blurNorm = blurSeverity.clamp(0.0, 1.0);

    // Scotoma: binary presence + count severity
    final scotomaPresenceScore = hasScotoma ? 0.5 : 0.0;
    final scotomaCountScore = (scotomaCount.clamp(0, 5) / 5.0) * 0.5;
    final scotomaNorm = scotomaPresenceScore + scotomaCountScore;

    final photopsiaNorm = photopsiaIntensity.clamp(0.0, 1.0);

    final diplopiaNorm = diplopiaPresent ? 1.0 : 0.0;

    // Duration: logarithmic curve — longer = worse, but diminishing returns
    // Map: 0 min → 0.0, 5 min → 0.3, 15 min → 0.5, 30 min → 0.7, 60+ min → 1.0
    final durationNorm = _normalizeDuration(onsetDurationMinutes);

    // --- Weighted Composite Score ---
    final composite = (blurNorm * _blurWeight) +
        (scotomaNorm * _scotomaWeight) +
        (photopsiaNorm * _photopsiaWeight) +
        (diplopiaNorm * _diplopiaWeight) +
        (durationNorm * _durationWeight);

    final clampedComposite = composite.clamp(0.0, 1.0);

    // --- Map to BP ---
    final systolic =
        (_minSystolic + (clampedComposite * (_maxSystolic - _minSystolic)))
            .round();
    final diastolic =
        (_minDiastolic + (clampedComposite * (_maxDiastolic - _minDiastolic)))
            .round();

    // --- Map to Risk Category ---
    final risk = _categorize(clampedComposite);

    // --- Urgency Message ---
    final (message, emoji) = _urgencyMessage(risk);

    return BPEstimation(
      estimatedSystolic: systolic,
      estimatedDiastolic: diastolic,
      risk: risk,
      compositeScore: clampedComposite,
      urgencyMessage: message,
      urgencyEmoji: emoji,
    );
  }

  /// Normalize onset duration to 0.0–1.0 using a logarithmic curve.
  static double _normalizeDuration(int minutes) {
    if (minutes <= 0) return 0.0;
    if (minutes >= 60) return 1.0;

    // Logarithmic mapping: log(1 + minutes) / log(1 + 60)
    // Smooth curve: rises steeply at first, then flattens.
    return math.log(1.0 + minutes) / math.log(61.0);
  }

  static BPRiskCategory _categorize(double score) {
    if (score < 0.20) return BPRiskCategory.normal;
    if (score < 0.45) return BPRiskCategory.elevated;
    if (score < 0.70) return BPRiskCategory.severe;
    return BPRiskCategory.critical;
  }

  static (String, String) _urgencyMessage(BPRiskCategory risk) {
    switch (risk) {
      case BPRiskCategory.normal:
        return ('Your vision appears normal. No immediate concerns.', '✅');
      case BPRiskCategory.elevated:
        return (
          'Monitor closely. Contact your provider if symptoms worsen.',
          '⚠️',
        );
      case BPRiskCategory.severe:
        return ('Seek medical attention within 1 hour.', '🔶');
      case BPRiskCategory.critical:
        return ('EMERGENCY: Go to the hospital NOW.', '🚨');
    }
  }
}
