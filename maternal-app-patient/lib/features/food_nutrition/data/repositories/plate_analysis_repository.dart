import 'package:flutter/foundation.dart';
import 'package:chiguru_app_interface/features/food_nutrition/core/constants/app_constants.dart';
import 'package:chiguru_app_interface/features/food_nutrition/domain/models/macro_info.dart';
import 'package:chiguru_app_interface/features/food_nutrition/domain/models/plate_nutrients.dart';
import '../datasources/sqlite_db_datasource.dart';
import '../datasources/tflite_model_datasource.dart';

class PlateAnalysisRepository {
  final TfliteModelDatasource _tfliteDatasource;
  final SqliteDbDatasource _dbDatasource;

  PlateAnalysisRepository({
    TfliteModelDatasource? tfliteDatasource,
    SqliteDbDatasource? dbDatasource,
  })  : _tfliteDatasource = tfliteDatasource ?? TfliteModelDatasource(),
        _dbDatasource = dbDatasource ?? SqliteDbDatasource();

  Future<void> init() async {
    await _tfliteDatasource.init();
    await _dbDatasource.init();
  }

  void dispose() {
    _tfliteDatasource.dispose();
    _dbDatasource.dispose();
  }

  /// Analyzes normalized image pixels and computes overall plate nutrients.
  Future<PlateNutrients> analyzePlate(List<double> normalizedInputImage) async {
    final predictions = await _tfliteDatasource.runInference(normalizedInputImage);

    double totalWeightG = 0.0;
    double totalCarbs = 0.0;
    double totalProtein = 0.0;
    double totalFat = 0.0;
    final List<Map<String, dynamic>> breakdown = [];

    for (final detection in predictions) {
      String targetClass = detection.label;
      final double confidence = detection.confidence;

      // Confidence < 70% triggers Generic_Food fallback
      if (confidence < AppConstants.fallbackConfidenceThreshold) {
        targetClass = 'Generic_Food';
      }

      final macroInfo = await _dbDatasource.fetchMacrosForClass(targetClass);
      if (macroInfo == null) continue;

      double calculatedWeight = 0.0;
      if (macroInfo.type == FoodType.discrete) {
        // Discrete food (e.g. Chapati, Dosa, Idli): count * base weight
        calculatedWeight = macroInfo.baseWeightG;
      } else {
        // Amorphous food (e.g. Lemon Rice, Dal): box area * reference volume weight
        final double boxArea = detection.rect.width * detection.rect.height;
        calculatedWeight = boxArea * macroInfo.baseWeightG;
      }

      final double carbs = (calculatedWeight / 100.0) * macroInfo.carbs100g;
      final double protein = (calculatedWeight / 100.0) * macroInfo.protein100g;
      final double fat = (calculatedWeight / 100.0) * macroInfo.fat100g;

      totalWeightG += calculatedWeight;
      totalCarbs += carbs;
      totalProtein += protein;
      totalFat += fat;

      breakdown.add({
        'detected_class': detection.label,
        'final_class': targetClass,
        'confidence': confidence,
        'weight_g': calculatedWeight,
        'carbs': carbs,
        'protein': protein,
        'fat': fat,
        'rect': detection.rect,
      });
    }

    return PlateNutrients(
      totalWeightG: totalWeightG,
      totalCarbs: totalCarbs,
      totalProtein: totalProtein,
      totalFat: totalFat,
      breakdown: breakdown,
    );
  }
}
