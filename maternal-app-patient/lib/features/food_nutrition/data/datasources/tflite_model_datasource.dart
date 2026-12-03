import 'package:chiguru_app_interface/core/platform/list_reshape.dart';
import 'package:chiguru_app_interface/core/platform/tflite_bridge.dart';
import 'package:chiguru_app_interface/features/food_nutrition/core/constants/app_constants.dart';
import 'package:chiguru_app_interface/features/food_nutrition/core/utils/nms_utils.dart';
import 'package:flutter/material.dart';

class TfliteModelDatasource {
  final TfliteBridge _bridge = TfliteBridge();

  Future<void> init() async {
    if (!TfliteBridge.isSupported || _bridge.isLoaded) return;
    try {
      await _bridge.loadFromAsset(AppConstants.modelAssetPath);
      debugPrint("TFLite Model loaded successfully from ${AppConstants.modelAssetPath}");
    } catch (e) {
      debugPrint("TFLite Model initialization failed: $e");
      rethrow;
    }
  }

  bool get isInitialized => !TfliteBridge.isSupported || _bridge.isLoaded;

  void dispose() {
    _bridge.close();
  }

  /// Runs object detection on a normalized float32 pixel buffer [1, 320, 320, 3].
  Future<List<PredictionItem>> runInference(List<double> normalizedInputImage) async {
    if (!TfliteBridge.isSupported) {
      return const [];
    }
    if (!_bridge.isLoaded) {
      throw Exception("TFLite Model Interpreter is not initialized.");
    }

    final input = reshape4dDouble(
      normalizedInputImage,
      1,
      AppConstants.inputSize,
      AppConstants.inputSize,
      3,
    );

    final outputShape = _bridge.getOutputShape(0);
    final numClasses = outputShape[1] - 4;
    final numAnchors = outputShape[2];

    final outputBuffer =
        create3dDoubleBuffer(outputShape[0], outputShape[1], outputShape[2]);

    _bridge.run(input, outputBuffer);

    final List<PredictionItem> candidates = [];

    for (int i = 0; i < numAnchors; i++) {
      double maxClassScore = 0.0;
      int classId = -1;

      for (int c = 0; c < numClasses; c++) {
        final double score = outputBuffer[0][c + 4][i];
        if (score > maxClassScore) {
          maxClassScore = score;
          classId = c;
        }
      }

      if (maxClassScore > AppConstants.confidenceThreshold &&
          classId >= 0 &&
          classId < AppConstants.foodLabels.length) {
        final double cx = outputBuffer[0][0][i];
        final double cy = outputBuffer[0][1][i];
        final double w = outputBuffer[0][2][i];
        final double h = outputBuffer[0][3][i];

        final double left = ((cx - w / 2) / AppConstants.inputSize).clamp(0.0, 1.0);
        final double top = ((cy - h / 2) / AppConstants.inputSize).clamp(0.0, 1.0);
        final double width = (w / AppConstants.inputSize).clamp(0.0, 1.0);
        final double height = (h / AppConstants.inputSize).clamp(0.0, 1.0);

        candidates.add(
          PredictionItem(
            classId: classId,
            label: AppConstants.foodLabels[classId],
            confidence: maxClassScore,
            rect: Rect.fromLTWH(left, top, width, height),
          ),
        );
      }
    }

    return NmsUtils.applyNMS(candidates, AppConstants.nmsIouThreshold);
  }
}
