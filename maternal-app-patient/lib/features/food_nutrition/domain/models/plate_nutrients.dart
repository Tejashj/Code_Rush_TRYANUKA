class PlateNutrients {
  final double totalWeightG;
  final double totalCarbs;
  final double totalProtein;
  final double totalFat;
  final List<Map<String, dynamic>> breakdown;

  PlateNutrients({
    required this.totalWeightG,
    required this.totalCarbs,
    required this.totalProtein,
    required this.totalFat,
    required this.breakdown,
  });

  double get totalCalories => (totalCarbs * 4) + (totalProtein * 4) + (totalFat * 9);
}
