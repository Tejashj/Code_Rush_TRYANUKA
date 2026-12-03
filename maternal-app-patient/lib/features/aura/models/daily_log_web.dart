class DailyLog {
  int id = -1;

  late DateTime date; // Normalized to midnight

  late int moodScore; // 1-10 scale

  late int hydrationLevel; // cups

  late bool pelvicFloorRepsCompleted;

  late double maternalSleepHours;

  late double infantSleepHours;

  late double sleepDebt; // Calculated as 8.0 - maternalSleepHours

  late String painPointsJson; // Serialized list of pain coordinates and severity

  late String behavioralNotes;
}
