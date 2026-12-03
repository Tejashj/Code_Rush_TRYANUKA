import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../database/schemas_native.dart';

final biometricStreamProvider = Provider<BiometricStreamManager>((ref) {
  return BiometricStreamManager();
});

/// Native Isar bridge to handle subjective biometric data ingestion.
class BiometricStreamManager {
  static final List<VisionBPRecord> webVisionHistory = [];

  Future<Isar?> get _db => IsarDatabase.instanceOrNull;

  Future<void> submitKinesthetic({
    required int kickCount,
    required bool hiccupRhythm,
    required MovementQuality quality,
    required bool lightening,
  }) async {
    final isar = await _db;
    if (isar == null) return;
    final record = KinestheticRecord()
      ..fetalKickCount = kickCount
      ..hiccupRhythm = hiccupRhythm
      ..movementQuality = quality
      ..lighteningIndicator = lightening
      ..timestamp = DateTime.now()
      ..syncStatus = SyncStatus.pending;

    await isar.writeTxn(() async {
      await isar.kinestheticRecords.put(record);
    });
  }

  Future<void> submitSensory({
    required List<String> visualField,
    required HeadacheLocation headacheLocation,
    required int airHungerScore,
  }) async {
    final isar = await _db;
    if (isar == null) return;
    final record = SensoryRecord()
      ..visualField = visualField
      ..headacheLocation = headacheLocation
      ..airHungerScore = airHungerScore
      ..timestamp = DateTime.now()
      ..syncStatus = SyncStatus.pending;

    await isar.writeTxn(() async {
      await isar.sensoryRecords.put(record);
    });
  }

  Future<void> submitExcretory({
    required int hydrationHue,
    required FluidTactile tactile,
  }) async {
    final isar = await _db;
    if (isar == null) return;
    final record = ExcretoryRecord()
      ..hydrationHue = hydrationHue
      ..fluidTactile = tactile
      ..timestamp = DateTime.now()
      ..syncStatus = SyncStatus.pending;

    await isar.writeTxn(() async {
      await isar.excretoryRecords.put(record);
    });
  }

  Future<void> submitPainProfile({
    required PainCategory category,
    required int durationMs,
    required int frequencyMs,
  }) async {
    final isar = await _db;
    if (isar == null) return;
    final record = PainProfileRecord()
      ..painCategory = category
      ..contractionDurationMs = durationMs
      ..contractionFrequencyMs = frequencyMs
      ..timestamp = DateTime.now()
      ..syncStatus = SyncStatus.pending;

    await isar.writeTxn(() async {
      await isar.painProfileRecords.put(record);
    });
  }

  Future<void> submitIntuition({
    required int wrongnessScore,
    required int nestingScore,
  }) async {
    final isar = await _db;
    if (isar == null) return;
    final record = IntuitionRecord()
      ..senseOfWrongnessScore = wrongnessScore
      ..nestingSurgeScore = nestingScore
      ..timestamp = DateTime.now()
      ..syncStatus = SyncStatus.pending;

    await isar.writeTxn(() async {
      await isar.intuitionRecords.put(record);
    });
  }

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

    final isar = await _db;
    if (isar == null) {
      webVisionHistory.add(record);
      return;
    }
    await isar.writeTxn(() async {
      await isar.visionBPRecords.put(record);
    });
  }

  Future<void> submitEdema({
    required PittingDepth depth,
  }) async {
    final isar = await _db;
    if (isar == null) return;
    final record = EdemaRecord()
      ..pittingDepth = depth
      ..timestamp = DateTime.now()
      ..syncStatus = SyncStatus.pending;

    await isar.writeTxn(() async {
      await isar.edemaRecords.put(record);
    });
  }

  Future<List<VisionBPRecord>> fetchRecentVisionRecords(int count) async {
    final isar = await _db;
    if (isar == null) return [];
    final fetched = await isar.visionBPRecords
        .where()
        .sortByTimestampDesc()
        .limit(count)
        .findAll();
    return fetched.reversed.toList();
  }
}
