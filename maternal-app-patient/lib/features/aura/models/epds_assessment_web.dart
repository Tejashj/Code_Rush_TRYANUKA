class EPDSAssessment {
  int id = -1;

  late DateTime date;

  late List<int> answers; // 10 answers (each 0 to 3)

  late int totalScore; // Sum of scores (reverse scored for Q3, 5-10)

  late bool isEmergencyLocked; // true if score >= 13 or Q10 > 0
}
