class MealLogEntry {
  final String id;
  final DateTime timestamp;
  final String mealName;
  final double calories;
  final double carbs;
  final double protein;
  final double fat;
  final List<String> detectedItems;

  MealLogEntry({
    required this.id,
    required this.timestamp,
    required this.mealName,
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fat,
    required this.detectedItems,
  });
}
