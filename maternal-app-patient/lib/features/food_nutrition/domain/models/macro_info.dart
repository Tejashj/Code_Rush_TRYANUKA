enum FoodType { discrete, amorphous }

class MacroInfo {
  final String foodClass;
  final FoodType type;
  final double baseWeightG;
  final double carbs100g;
  final double protein100g;
  final double fat100g;

  MacroInfo({
    required this.foodClass,
    required this.type,
    required this.baseWeightG,
    required this.carbs100g,
    required this.protein100g,
    required this.fat100g,
  });

  factory MacroInfo.fromMap(Map<String, dynamic> map) {
    return MacroInfo(
      foodClass: map['food_class'] as String,
      type: map['type'] == 'discrete' ? FoodType.discrete : FoodType.amorphous,
      baseWeightG: (map['base_weight_g'] as num).toDouble(),
      carbs100g: (map['carbs_100g'] as num).toDouble(),
      protein100g: (map['protein_100g'] as num).toDouble(),
      fat100g: (map['fat_100g'] as num).toDouble(),
    );
  }
}
