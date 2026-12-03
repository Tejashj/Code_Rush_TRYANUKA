class AppConstants {
  // Model Input Configuration
  static const int inputSize = 320;

  // Food Class Labels (ordered matching model output indices)
  static const List<String> foodLabels = [
    'Chapati',
    'Lemon_Rice',
    'Dal',
    'Dosa',
    'Idli',
    'Generic_Food',
  ];

  // Asset Paths
  static const String modelAssetPath = 'assets/ml/best_float16.tflite';
  static const String databaseAssetPath = 'assets/food_nutrition.db';
  static const String samplePlateAssetPath = 'assets/sample_plate.jpg';

  // Thresholds
  static const double confidenceThreshold = 0.25;
  static const double nmsIouThreshold = 0.45;
  static const double fallbackConfidenceThreshold = 0.70;

  // Daily Nutrient Goals Default Values
  static const double defaultTargetCalories = 2000.0;
  static const double defaultTargetCarbs = 250.0;
  static const double defaultTargetProtein = 80.0;
  static const double defaultTargetFat = 70.0;
}
