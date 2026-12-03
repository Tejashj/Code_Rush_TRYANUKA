import 'dart:async';
import 'dart:convert';
import 'package:chiguru_app_interface/features/aura/models/biometric_data_native.dart';
import 'package:chiguru_app_interface/features/aura/models/daily_log_native.dart';
import 'package:chiguru_app_interface/features/aura/models/epds_assessment_native.dart';
import 'package:chiguru_app_interface/features/aura/models/sync_queue_native.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

class SecureDatabaseService {
  final Isar? isar;

  SecureDatabaseService(this.isar);

  static Future<SecureDatabaseService> init() async {
    final existing = Isar.getInstance('aura');
    if (existing != null) {
      return SecureDatabaseService(existing);
    }

    final dir = await getApplicationDocumentsDirectory();
    final isarInstance = await Isar.open(
      [
        DailyLogSchema,
        EPDSAssessmentSchema,
        BiometricDataSchema,
        SyncQueueSchema,
      ],
      name: 'aura',
      directory: dir.path,
    );

    return SecureDatabaseService(isarInstance);
  }

  Future<void> _enqueueSync(
      String operation, String collection, String recordId, String payload) async {
    final entry = SyncQueue()
      ..operation = operation
      ..collectionName = collection
      ..recordId = recordId
      ..payloadJson = payload
      ..timestamp = DateTime.now()
      ..processed = false;

    await isar!.syncQueues.put(entry);
  }

  // --- DailyLog Operations ---
  Stream<List<DailyLog>> watchDailyLogs() {
    return isar!.dailyLogs.where().sortByDateDesc().watch(fireImmediately: true);
  }

  Future<List<DailyLog>> getAllDailyLogs() async {
    return await isar!.dailyLogs.where().sortByDateDesc().findAll();
  }

  Future<DailyLog?> getTodayLog() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return await isar!.dailyLogs.filter().dateEqualTo(today).findFirst();
  }

  Future<void> saveDailyLog(DailyLog log) async {
    final d = log.date;
    log.date = DateTime(d.year, d.month, d.day);

    await isar!.writeTxn(() async {
      final id = await isar!.dailyLogs.put(log);
      log.id = id;
      await _enqueueSync('UPSERT', 'DailyLog', id.toString(), _serializeDailyLog(log));
    });
  }

  String _serializeDailyLog(DailyLog log) {
    dynamic decodedPain;
    try {
      decodedPain =
          log.painPointsJson.isNotEmpty ? jsonDecode(log.painPointsJson) : [];
    } catch (_) {
      decodedPain = [];
    }
    return jsonEncode({
      'id': log.id,
      'date': log.date.toIso8601String(),
      'moodScore': log.moodScore,
      'hydrationLevel': log.hydrationLevel,
      'pelvicFloorRepsCompleted': log.pelvicFloorRepsCompleted,
      'maternalSleepHours': log.maternalSleepHours,
      'infantSleepHours': log.infantSleepHours,
      'sleepDebt': log.sleepDebt,
      'painPointsJson': decodedPain,
      'behavioralNotes': log.behavioralNotes,
    });
  }

  // --- EPDSAssessment Operations ---
  Stream<List<EPDSAssessment>> watchEPDSAssessments() {
    return isar!.ePDSAssessments
        .where()
        .sortByDateDesc()
        .watch(fireImmediately: true);
  }

  Future<List<EPDSAssessment>> getAllEPDSAssessments() async {
    return await isar!.ePDSAssessments.where().sortByDateDesc().findAll();
  }

  Future<EPDSAssessment?> getLastEPDSAssessment() async {
    return await isar!.ePDSAssessments.where().sortByDateDesc().findFirst();
  }

  Future<void> saveEPDSAssessment(EPDSAssessment assessment) async {
    await isar!.writeTxn(() async {
      final id = await isar!.ePDSAssessments.put(assessment);
      assessment.id = id;
      await _enqueueSync(
          'UPSERT', 'EPDSAssessment', id.toString(), _serializeEPDS(assessment));
    });
  }

  String _serializeEPDS(EPDSAssessment assessment) {
    return jsonEncode({
      'id': assessment.id,
      'date': assessment.date.toIso8601String(),
      'answers': assessment.answers,
      'totalScore': assessment.totalScore,
      'isEmergencyLocked': assessment.isEmergencyLocked,
    });
  }

  // --- BiometricData Operations ---
  Stream<List<BiometricData>> watchBiometrics() {
    return isar!.biometricDatas
        .where()
        .sortByTimestampDesc()
        .watch(fireImmediately: true);
  }

  Future<List<BiometricData>> getAllBiometrics() async {
    return await isar!.biometricDatas.where().sortByTimestampDesc().findAll();
  }

  Future<void> saveBiometricData(BiometricData data) async {
    await isar!.writeTxn(() async {
      final id = await isar!.biometricDatas.put(data);
      data.id = id;
      await _enqueueSync(
          'UPSERT', 'BiometricData', id.toString(), _serializeBiometric(data));
    });
  }

  String _serializeBiometric(BiometricData bio) {
    return jsonEncode({
      'id': bio.id,
      'timestamp': bio.timestamp.toIso8601String(),
      'heartRate': bio.heartRate,
      'spo2': bio.spo2,
      'hrv': bio.hrv,
    });
  }

  Future<List<SyncQueue>> getPendingSyncRecords() async {
    return await isar!.syncQueues.filter().processedEqualTo(false).findAll();
  }

  Future<void> markSyncRecordProcessed(Id id) async {
    await isar!.writeTxn(() async {
      final record = await isar!.syncQueues.get(id);
      if (record != null) {
        record.processed = true;
        await isar!.syncQueues.put(record);
      }
    });
  }
}
