import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chiguru_app_interface/features/food_nutrition/core/constants/app_constants.dart';
import 'package:chiguru_app_interface/features/food_nutrition/domain/models/meal_log_entry.dart';
import 'package:chiguru_app_interface/features/food_nutrition/domain/models/plate_nutrients.dart';

final foodTrackerProvider = ChangeNotifierProvider<FoodTrackerNotifier>(
  (ref) => FoodTrackerNotifier.instance,
);

class FoodTrackerNotifier extends ChangeNotifier {
  static final FoodTrackerNotifier instance = FoodTrackerNotifier();
  double _loggedCalories = 640.0;
  double _loggedCarbs = 86.0;
  double _loggedProtein = 24.0;
  double _loggedFat = 18.0;

  final double targetCalories = AppConstants.defaultTargetCalories;
  final double targetCarbs = AppConstants.defaultTargetCarbs;
  final double targetProtein = AppConstants.defaultTargetProtein;
  final double targetFat = AppConstants.defaultTargetFat;

  final List<MealLogEntry> _mealHistory = [
    MealLogEntry(
      id: '1',
      timestamp: DateTime.now().subtract(const Duration(hours: 4)),
      mealName: 'Breakfast Plate',
      calories: 640.0,
      carbs: 86.0,
      protein: 24.0,
      fat: 18.0,
      detectedItems: ['Chapati', 'Dal'],
    ),
  ];

  double get loggedCalories => _loggedCalories;
  double get loggedCarbs => _loggedCarbs;
  double get loggedProtein => _loggedProtein;
  double get loggedFat => _loggedFat;
  List<MealLogEntry> get mealHistory => List.unmodifiable(_mealHistory);

  void logPlateNutrients(PlateNutrients nutrients, {String mealName = 'Scanned Plate'}) {
    _loggedCalories += nutrients.totalCalories;
    _loggedCarbs += nutrients.totalCarbs;
    _loggedProtein += nutrients.totalProtein;
    _loggedFat += nutrients.totalFat;

    final List<String> items = nutrients.breakdown
        .map((item) => item['final_class'] as String)
        .toList();

    _mealHistory.insert(
      0,
      MealLogEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        timestamp: DateTime.now(),
        mealName: mealName,
        calories: nutrients.totalCalories,
        carbs: nutrients.totalCarbs,
        protein: nutrients.totalProtein,
        fat: nutrients.totalFat,
        detectedItems: items,
      ),
    );

    notifyListeners();
  }

  void resetDailyLog() {
    _loggedCalories = 0.0;
    _loggedCarbs = 0.0;
    _loggedProtein = 0.0;
    _loggedFat = 0.0;
    _mealHistory.clear();
    notifyListeners();
  }
}
