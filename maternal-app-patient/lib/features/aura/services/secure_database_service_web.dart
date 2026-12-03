import 'dart:async';
import 'package:chiguru_app_interface/features/aura/models/biometric_data_web.dart';
import 'package:chiguru_app_interface/features/aura/models/daily_log_web.dart';
import 'package:chiguru_app_interface/features/aura/models/epds_assessment_web.dart';
import 'package:chiguru_app_interface/features/aura/models/sync_queue_web.dart';

class SecureDatabaseService {
  final List<DailyLog> _webLogs = [];
  final List<EPDSAssessment> _webEpds = [];
  final List<BiometricData> _webBio = [];
  final List<SyncQueue> _webQueue = [];
  final _webLogsController = StreamController<List<DailyLog>>.broadcast();
  final _webEpdsController = StreamController<List<EPDSAssessment>>.broadcast();
  final _webBioController = StreamController<List<BiometricData>>.broadcast();

  SecureDatabaseService([Object? _unused]);

  static Future<SecureDatabaseService> init() async {
    return SecureDatabaseService();
  }

  Stream<List<DailyLog>> watchDailyLogs() {
    Future.microtask(() => _webLogsController.add(List.of(_webLogs)));
    return _webLogsController.stream;
  }

  Future<List<DailyLog>> getAllDailyLogs() async => List.of(_webLogs);

  Future<DailyLog?> getTodayLog() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    for (final l in _webLogs) {
      if (l.date == today) return l;
    }
    return null;
  }

  Future<void> saveDailyLog(DailyLog log) async {
    final d = log.date;
    log.date = DateTime(d.year, d.month, d.day);
    _webLogs.removeWhere((e) => e.date == log.date);
    _webLogs.insert(0, log);
    _webLogsController.add(List.of(_webLogs));
  }

  Stream<List<EPDSAssessment>> watchEPDSAssessments() {
    Future.microtask(() => _webEpdsController.add(List.of(_webEpds)));
    return _webEpdsController.stream;
  }

  Future<List<EPDSAssessment>> getAllEPDSAssessments() async => List.of(_webEpds);

  Future<EPDSAssessment?> getLastEPDSAssessment() async =>
      _webEpds.isNotEmpty ? _webEpds.first : null;

  Future<void> saveEPDSAssessment(EPDSAssessment assessment) async {
    _webEpds.insert(0, assessment);
    _webEpdsController.add(List.of(_webEpds));
  }

  Stream<List<BiometricData>> watchBiometrics() {
    Future.microtask(() => _webBioController.add(List.of(_webBio)));
    return _webBioController.stream;
  }

  Future<List<BiometricData>> getAllBiometrics() async => List.of(_webBio);

  Future<void> saveBiometricData(BiometricData data) async {
    _webBio.insert(0, data);
    _webBioController.add(List.of(_webBio));
  }

  Future<List<SyncQueue>> getPendingSyncRecords() async =>
      _webQueue.where((e) => !e.processed).toList();

  Future<void> markSyncRecordProcessed(int id) async {}
}
