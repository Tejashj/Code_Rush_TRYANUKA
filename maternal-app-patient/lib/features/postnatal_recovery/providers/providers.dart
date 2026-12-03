import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chiguru_app_interface/features/postnatal_recovery/services/database_service.dart';
import 'package:chiguru_app_interface/features/postnatal_recovery/services/alert_service.dart';
import 'package:chiguru_app_interface/features/postnatal_recovery/models/daily_log.dart';
import 'package:chiguru_app_interface/features/postnatal_recovery/models/emergency_resource.dart';

final postnatalTabIndexProvider = StateProvider<int>((ref) => 0);

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  throw UnimplementedError('databaseServiceProvider is not overridden');
});

final alertServiceProvider = Provider<AlertService>((ref) {
  return AlertService();
});

final logsStreamProvider = StreamProvider<List<DailyLog>>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return db.watchAllLogs();
}, dependencies: [databaseServiceProvider]);

final resourcesFutureProvider = FutureProvider<List<EmergencyResource>>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return db.getAllResources();
}, dependencies: [databaseServiceProvider]);

final todayLogProvider = FutureProvider<DailyLog?>((ref) {
  final db = ref.watch(databaseServiceProvider);
  ref.watch(logsStreamProvider);
  return db.getTodayLog();
}, dependencies: [databaseServiceProvider, logsStreamProvider]);
