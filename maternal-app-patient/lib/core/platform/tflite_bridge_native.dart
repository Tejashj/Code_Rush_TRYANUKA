import 'package:tflite_flutter/tflite_flutter.dart';

class TfliteBridge {
  static bool get isSupported => true;

  Interpreter? _interpreter;

  Future<void> loadFromAsset(
    String assetPath, {
    int threads = 2,
    bool useXnnpack = true,
  }) async {
    final options = InterpreterOptions()..threads = threads;
    if (useXnnpack) {
      try {
        options.addDelegate(XNNPackDelegate());
      } catch (_) {
        // Safe fallback to CPU threads if XNNPACK delegate is unavailable.
      }
    }
    _interpreter = await Interpreter.fromAsset(assetPath, options: options);
  }

  bool get isLoaded => _interpreter != null;

  List<int> getInputShape([int index = 0]) =>
      _interpreter!.getInputTensor(index).shape;

  List<int> getOutputShape([int index = 0]) =>
      _interpreter!.getOutputTensor(index).shape;

  void run(Object input, Object output) {
    _interpreter!.run(input, output);
  }

  void close() {
    _interpreter?.close();
    _interpreter = null;
  }
}
