import 'package:chiguru_app_interface/features/food_nutrition/domain/models/macro_info.dart';

class SqliteDbDatasource {
  static final Map<String, MacroInfo> _webFallback = {
    'Chapati': MacroInfo(
      foodClass: 'Chapati',
      type: FoodType.discrete,
      baseWeightG: 40,
      carbs100g: 46,
      protein100g: 8,
      fat100g: 3,
    ),
    'Lemon_Rice': MacroInfo(
      foodClass: 'Lemon_Rice',
      type: FoodType.amorphous,
      baseWeightG: 150,
      carbs100g: 30,
      protein100g: 4,
      fat100g: 5,
    ),
    'Dal': MacroInfo(
      foodClass: 'Dal',
      type: FoodType.amorphous,
      baseWeightG: 120,
      carbs100g: 15,
      protein100g: 7,
      fat100g: 4,
    ),
    'Dosa': MacroInfo(
      foodClass: 'Dosa',
      type: FoodType.discrete,
      baseWeightG: 80,
      carbs100g: 28,
      protein100g: 4,
      fat100g: 7,
    ),
    'Idli': MacroInfo(
      foodClass: 'Idli',
      type: FoodType.discrete,
      baseWeightG: 50,
      carbs100g: 28,
      protein100g: 6,
      fat100g: 1,
    ),
    'Generic_Food': MacroInfo(
      foodClass: 'Generic_Food',
      type: FoodType.amorphous,
      baseWeightG: 100,
      carbs100g: 20,
      protein100g: 5,
      fat100g: 4,
    ),
  };

  bool _initialized = false;

  Future<void> init() async {
    _initialized = true;
  }

  bool get isInitialized => _initialized;

  void dispose() {
    _initialized = false;
  }

  Future<MacroInfo?> fetchMacrosForClass(String foodClass) async {
    return _webFallback[foodClass] ?? _webFallback['Generic_Food'];
  }
}
