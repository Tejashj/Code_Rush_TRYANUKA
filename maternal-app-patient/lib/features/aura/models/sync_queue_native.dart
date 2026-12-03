import 'package:isar/isar.dart';

part 'sync_queue.g.dart';

@collection
class SyncQueue {
  Id id = Isar.autoIncrement;

  late String operation; // 'INSERT', 'UPDATE', 'DELETE'

  late String collectionName; // 'DailyLog', 'EPDSAssessment', 'BiometricData'

  late String recordId; // Local Isar ID as string

  late String payloadJson; // Serialized record data

  late DateTime timestamp;

  late bool processed;
}
