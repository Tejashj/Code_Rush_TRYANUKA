import 'package:chiguru_app_interface/services/ml/edge_ml_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EdgeMlEngine 3-model edge architecture', () {
    test('exposes exact 3 TFLite asset paths', () {
      expect(
        EdgeMlEngine.sensorTelemetry1dAsset,
        'assets/ml/chiguru_sensor_telemetry_1d.tflite',
      );
      expect(
        EdgeMlEngine.maternalTwinEngineAsset,
        'assets/ml/chiguru_maternal_twin_engine.tflite',
      );
      expect(
        EdgeMlEngine.mealYoloInt8Asset,
        'assets/ml/best_int8.tflite',
      );
    });

    test('falls back safely without throwing when native TFLite is unavailable',
        () async {
      final engine = EdgeMlEngine.instance;
      expect(
        await engine.predictVitalsAndFetalRisk(List.filled(16, 0.5)),
        isNull,
      );
      expect(
        await engine.predictSensorTelemetry1d(
          ecgCh0: List.filled(600, 0.1),
          ppgCh1: List.filled(600, 0.2),
          fsrCh2: List.filled(600, 0.0),
        ),
        isNull,
      );
      expect(
        await engine.predictKickContraction(
          List.filled(300, 0.0),
          List.filled(300, 0.1),
        ),
        isNull,
      );
      expect(await engine.getMealDetectorBridge(), isNull);
    });
  });
}
