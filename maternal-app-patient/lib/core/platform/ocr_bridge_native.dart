import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrBridge {
  static bool get isSupported => true;

  static Future<String> extractTextFromPath(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final textRecognizer = TextRecognizer(
      script: TextRecognitionScript.latin,
    );
    try {
      final recognizedText = await textRecognizer.processImage(inputImage);
      final buffer = StringBuffer();
      for (final block in recognizedText.blocks) {
        for (final line in block.lines) {
          buffer.writeln(line.text);
        }
        buffer.writeln();
      }
      return buffer.toString().trim();
    } finally {
      await textRecognizer.close();
    }
  }
}
