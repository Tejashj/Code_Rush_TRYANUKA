import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/schemas_web.dart';

final biometricStreamProvider = Provider<BiometricStreamManager>((ref) {
  return BiometricStreamManager();
});

/// Web in-memory fallback for Subjective Vitals stream manager.
class BiometricStreamManager {
  static final List<VisionBPRecord> webVisionHistory = [];

  Future<void> submitKinesthetic({
    required int kickCount,
    required bool hiccupRhythm,
    required MovementQuality quality,
    required bool lightening,
  }) async {}

  Future<void> submitSensory({
    required List<String> visualField,
    required HeadacheLocation headacheLocation,
    required int airHungerScore,
  }) async {}

  Future<void> submitExcretory({
    required int hydrationHue,
    required FluidTactile tactile,
  }) async {}

  Future<void> submitPainProfile({
    required PainCategory category,
    required int durationMs,
    required int frequencyMs,
  }) async {}

  Future<void> submitIntuition({
    required int wrongnessScore,
    required int nestingScore,
  }) async {}

  Future<void> submitVisionBP({
    required double blurSeverity,
    required bool hasScotoma,
    required int scotomaCount,
    required double photopsiaIntensity,
    required bool diplopiaPresent,
    required int onsetDurationMinutes,
    required BPRiskCategory risk,
    required int estimatedSystolic,
    required int estimatedDiastolic,
  }) async {
    final record = VisionBPRecord()
      ..blurSeverity = blurSeverity
      ..hasScotoma = hasScotoma
      ..scotomaCount = scotomaCount
      ..photopsiaIntensity = photopsiaIntensity
      ..diplopiaPresent = diplopiaPresent
      ..onsetDurationMinutes = onsetDurationMinutes
      ..estimatedRisk = risk
      ..estimatedSystolic = estimatedSystolic
      ..estimatedDiastolic = estimatedDiastolic
      ..timestamp = DateTime.now()
      ..syncStatus = SyncStatus.pending;
    webVisionHistory.add(record);
  }

  Future<void> submitEdema({
    required PittingDepth depth,
  }) async {}

  Future<List<VisionBPRecord>> fetchRecentVisionRecords(int count) async {
    return webVisionHistory.length > count
        ? webVisionHistory.sublist(webVisionHistory.length - count)
        : List.of(webVisionHistory);
  }
}
