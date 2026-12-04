class TfliteBridge {
  static bool get isSupported => false;

  Future<void> loadFromAsset(
    String assetPath, {
    int threads = 2,
    bool useXnnpack = true,
  }) async {
    throw UnsupportedError('On-device TFLite inference is not available on Web.');
  }

  bool get isLoaded => false;

  List<int> getInputShape([int index = 0]) => const [];
  List<int> getOutputShape([int index = 0]) => const [];

  void run(Object input, Object output) {
    throw UnsupportedError('On-device TFLite inference is not available on Web.');
  }

  void close() {}
}
