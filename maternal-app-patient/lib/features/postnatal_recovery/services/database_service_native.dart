import 'dart:async';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:chiguru_app_interface/features/postnatal_recovery/models/daily_log_native.dart';
import 'package:chiguru_app_interface/features/postnatal_recovery/models/emergency_resource_native.dart';

class DatabaseService {
  final Isar? isar;

  DatabaseService(this.isar);

  static Future<DatabaseService> init() async {
    final existing = Isar.getInstance('postnatal_recovery');
    if (existing != null) {
      return DatabaseService(existing);
    }
    final dir = await getApplicationDocumentsDirectory();
    final isarInstance = await Isar.open(
      [DailyLogSchema, EmergencyResourceSchema],
      name: 'postnatal_recovery',
      directory: dir.path,
    );
    final service = DatabaseService(isarInstance);
    await service.seedInitialResourcesIfNeeded();
    await service.seedDummyLogsIfNeeded();
    return service;
  }

  Future<void> seedDummyLogsIfNeeded() async {
    final count = await isar!.dailyLogs.count();
    if (count == 0) {
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final List<DailyLog> logs = [
        DailyLog()
          ..date = todayStart.subtract(const Duration(days: 7))
          ..moodScore = 4
          ..sleepHours = 5.5
          ..hydrationLevel = 4
          ..pelvicFloorRepsCompleted = true
          ..behavioralNotes =
              'Day 7 ago: High fatigue, felt overwhelmed, baby woke up multiple times.',
        DailyLog()
          ..date = todayStart.subtract(const Duration(days: 6))
          ..moodScore = 5
          ..sleepHours = 6.0
          ..hydrationLevel = 5
          ..pelvicFloorRepsCompleted = false
          ..behavioralNotes =
              'Day 6 ago: A bit better, managed to rest during the afternoon window.',
        DailyLog()
          ..date = todayStart.subtract(const Duration(days: 5))
          ..moodScore = 4
          ..sleepHours = 5.0
          ..hydrationLevel = 6
          ..pelvicFloorRepsCompleted = true
          ..behavioralNotes =
              'Day 5 ago: Struggles with fatigue continue, managed pelvic floor exercises.',
        DailyLog()
          ..date = todayStart.subtract(const Duration(days: 4))
          ..moodScore = 6
          ..sleepHours = 7.5
          ..hydrationLevel = 8
          ..pelvicFloorRepsCompleted = true
          ..behavioralNotes =
              'Day 4 ago: Partner took night shift! Slept 4 hours straight. Feels amazing.',
        DailyLog()
          ..date = todayStart.subtract(const Duration(days: 3))
          ..moodScore = 7
          ..sleepHours = 7.0
          ..hydrationLevel = 7
          ..pelvicFloorRepsCompleted = true
          ..behavioralNotes =
              'Day 3 ago: Went for a short 10-minute walk. High spirits.',
        DailyLog()
          ..date = todayStart.subtract(const Duration(days: 2))
          ..moodScore = 6
          ..sleepHours = 6.5
          ..hydrationLevel = 9
          ..pelvicFloorRepsCompleted = false
          ..behavioralNotes =
              'Day 2 ago: Slept during baby\'s morning nap. Drinking plenty of water.',
        DailyLog()
          ..date = todayStart.subtract(const Duration(days: 1))
          ..moodScore = 8
          ..sleepHours = 8.0
          ..hydrationLevel = 8
          ..pelvicFloorRepsCompleted = true
          ..behavioralNotes =
              'Day 1 ago: Rested well during shift changes. Recovery is progressing.',
      ];

      await isar!.writeTxn(() async {
        await isar!.dailyLogs.putAll(logs);
      });
    }
  }

  Future<void> seedInitialResourcesIfNeeded() async {
    final count = await isar!.emergencyResources.count();
    if (count == 0) {
      final resources = [
        EmergencyResource()
          ..title = 'Baby Blues vs. Postpartum Depression (PPD)'
          ..category = 'Care Guide'
          ..content = 'It is critical to distinguish between transient baby blues and clinical postpartum depression:\n\n'
              '• Baby Blues: Affects up to 80% of new mothers. Starts a few days after birth and lasts up to 2 weeks. Characterized by sudden mood swings, weeping, anxiety, and sleep issues. Typically resolves on its own with rest and support.\n\n'
              '• Postpartum Depression (PPD): Affects about 15% of new mothers. Symptoms are more intense and last longer than 2 weeks. Can start anytime within the first year. Characterized by severe mood swings, fatigue, inability to bond with the baby, feelings of worthlessness, or thoughts of self-harm.'
          ..instructions = 'If symptoms persist beyond 2 weeks, interfere with daily baby care, or cause extreme distress, seek support from a doctor immediately. Treatment (therapy, medication, support groups) is highly effective.',
        EmergencyResource()
          ..title = 'Immediate Crisis Contacts'
          ..category = 'Crisis Protocol'
          ..content = 'If you are in distress or having thoughts of self-harm, please reach out to these free, 24/7 confidential services:'
          ..instructions = '• US Maternal Mental Health Hotline: Call or text 1-833-TLC-MAMA (1-833-852-6262).\n'
              '• Suicide & Crisis Lifeline: Call or text 988.\n'
              '• Crisis Text Line: Text HOME to 741741.\n'
              '• In case of emergency: Call 911 or visit the nearest ER.',
        EmergencyResource()
          ..title = '4-7-8 Breathing Exercise'
          ..category = 'Breathing Exercise'
          ..content = 'A natural tranquilizer for the nervous system to ease acute stress and anxiety.'
          ..instructions = '1. Inhale quietly through your nose for 4 seconds.\n'
              '2. Hold your breath for 7 seconds.\n'
              '3. Exhale completely through your mouth making a "whoosh" sound for 8 seconds.\n'
              '4. Repeat this 4 times.',
        EmergencyResource()
          ..title = 'CBT Thought Reframing'
          ..category = 'CBT Reframing'
          ..content = 'Identify cognitive distortions common in postpartum exhaustion and replace them with compassionate, rational thoughts.'
          ..instructions = '• INTROSPECT: "I am a bad mother because I\'m so tired and overwhelmed."\n'
              '• EXAMINE: Fatigue is a normal biological response to sleep deprivation, not a sign of poor parenting.\n'
              '• REFRAME: "I am doing my best. I am exhausted, and that is okay. Resting is an act of care for both myself and my baby."',
      ];
      await isar!.writeTxn(() async {
        await isar!.emergencyResources.putAll(resources);
      });
    }
  }

  Stream<List<DailyLog>> watchAllLogs() {
    return isar!.dailyLogs.where().sortByDateDesc().watch(fireImmediately: true);
  }

  Future<List<DailyLog>> getAllLogs() async {
    return await isar!.dailyLogs.where().sortByDateDesc().findAll();
  }

  Future<DailyLog?> getTodayLog() async {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    return await isar!.dailyLogs.filter().dateEqualTo(todayStart).findFirst();
  }

  Future<void> saveDailyLog(DailyLog log) async {
    final d = log.date;
    log.date = DateTime(d.year, d.month, d.day);
    await isar!.writeTxn(() async {
      await isar!.dailyLogs.put(log);
    });
  }

  Future<void> deleteDailyLog(Id id) async {
    await isar!.writeTxn(() async {
      await isar!.dailyLogs.delete(id);
    });
  }

  Future<List<EmergencyResource>> getAllResources() async {
    return await isar!.emergencyResources.where().findAll();
  }

  Future<List<EmergencyResource>> getResourcesByCategory(String category) async {
    return await isar!.emergencyResources
        .filter()
        .categoryEqualTo(category)
        .findAll();
  }
}
