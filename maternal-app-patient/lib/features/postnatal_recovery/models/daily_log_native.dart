import 'package:isar/isar.dart';

part 'daily_log.g.dart';

@collection
class DailyLog {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late DateTime date; // Store date normalized to midnight

  late int moodScore; // 1-10 scale

  late double sleepHours;

  late int hydrationLevel; // cups/glasses

  late bool pelvicFloorRepsCompleted;

  late String behavioralNotes;
}
