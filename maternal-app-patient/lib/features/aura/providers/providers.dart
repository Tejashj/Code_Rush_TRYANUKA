import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chiguru_app_interface/features/aura/services/secure_database_service.dart';
import 'package:chiguru_app_interface/features/aura/services/sync_queue_service.dart';
import 'package:chiguru_app_interface/features/aura/services/ble_wearable_service.dart';
import 'package:chiguru_app_interface/features/aura/services/alert_service.dart';
import 'package:chiguru_app_interface/features/aura/models/daily_log.dart';
import 'package:chiguru_app_interface/features/aura/models/epds_assessment.dart';
import 'package:chiguru_app_interface/features/aura/models/biometric_data.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

final databaseServiceProvider = Provider<SecureDatabaseService>((ref) {
  throw UnimplementedError('databaseServiceProvider not overridden');
});

final syncQueueServiceProvider = Provider<SyncQueueService>((ref) {
  throw UnimplementedError('syncQueueServiceProvider not overridden');
});

final bleWearableServiceProvider = Provider<BleWearableService>((ref) {
  throw UnimplementedError('bleWearableServiceProvider not overridden');
});

final alertServiceProvider = Provider<AlertService>((ref) {
  throw UnimplementedError('alertServiceProvider not overridden');
});

final auraTabIndexProvider = StateProvider<int>((ref) => 0);

// Logs stream
final logsStreamProvider = StreamProvider<List<DailyLog>>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return db.watchDailyLogs();
});

final todayLogProvider = FutureProvider<DailyLog?>((ref) {
  final db = ref.watch(databaseServiceProvider);
  ref.watch(logsStreamProvider);
  return db.getTodayLog();
});

// EPDS assessments stream
final epdsStreamProvider = StreamProvider<List<EPDSAssessment>>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return db.watchEPDSAssessments();
});

final lastEPDSAssessmentProvider = FutureProvider<EPDSAssessment?>((ref) {
  final db = ref.watch(databaseServiceProvider);
  ref.watch(epdsStreamProvider);
  return db.getLastEPDSAssessment();
});

// Clinical emergency lock status based on EPDS score >= 13 or Q10 > 0
final epdsLockProvider = Provider<bool>((ref) {
  final lastEpds = ref.watch(lastEPDSAssessmentProvider).value;
  if (lastEpds == null) return false;
  return lastEpds.isEmergencyLocked;
});

// Biometrics streams (BLE + history)
final biometricsStreamProvider = StreamProvider<List<BiometricData>>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return db.watchBiometrics();
});

final liveBiometricProvider = StreamProvider<BiometricData>((ref) {
  final ble = ref.watch(bleWearableServiceProvider);
  return ble.biometricStream;
});

// Connectivity Provider
final connectivityStreamProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  return Connectivity().onConnectivityChanged;
});

final isOnlineProvider = Provider<bool>((ref) {
  final results = ref.watch(connectivityStreamProvider).value;
  if (results == null) return false;
  return results.any((r) => r == ConnectivityResult.wifi || r == ConnectivityResult.mobile);
});
