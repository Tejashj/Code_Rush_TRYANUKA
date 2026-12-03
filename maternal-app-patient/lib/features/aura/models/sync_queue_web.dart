class SyncQueue {
  int id = -1;

  late String operation; // 'INSERT', 'UPDATE', 'DELETE'

  late String collectionName; // 'DailyLog', 'EPDSAssessment', 'BiometricData'

  late String recordId; // Local Isar ID as string

  late String payloadJson; // Serialized record data

  late DateTime timestamp;

  late bool processed;
}
