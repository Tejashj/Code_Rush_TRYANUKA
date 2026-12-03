import 'dart:typed_data';

import 'package:chiguru_app_interface/features/anemia_screener/services/color_calibration_processor.dart';
import 'package:chiguru_app_interface/features/camera_ppg/services/camera_ppg_signal_extractor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  group('ColorCalibrationProcessor', () {
    test('white-balance calibration normalizes warm cast and yields higher a* for perfused tissue', () {
      final perfused = ColorCalibrationProcessor.analyzeMeanRgb(
        r01: 0.84,
        g01: 0.45,
        b01: 0.43,
        whiteRefR01: 0.96,
        whiteRefG01: 0.95,
        whiteRefB01: 0.94,
      );
      final pale = ColorCalibrationProcessor.analyzeMeanRgb(
        r01: 0.66,
        g01: 0.63,
        b01: 0.61,
        whiteRefR01: 0.96,
        whiteRefG01: 0.95,
        whiteRefB01: 0.94,
      );

      expect(perfused.whiteBalanceCalibrated, isTrue);
      expect(perfused.aStar, greaterThan(pale.aStar));
      expect(perfused.erythemaIndex, greaterThan(pale.erythemaIndex));
    });

    test('processImageBytes extracts calibrated 64x64x3 patch', () {
      final canvas = img.Image(width: 100, height: 100);
      for (int y = 0; y < 100; y++) {
        for (int x = 0; x < 100; x++) {
          if (x >= 70 && y <= 20) {
            canvas.setPixelRgb(x, y, 245, 245, 245);
          } else {
            canvas.setPixelRgb(x, y, 210, 120, 115);
          }
        }
      }
      final bytes = Uint8List.fromList(img.encodePng(canvas));
      final metrics = ColorCalibrationProcessor.processImageBytes(bytes);

      expect(metrics, isNotNull);
      expect(metrics!.whiteBalanceCalibrated, isTrue);
      expect(metrics.patch64x64x3, isNotNull);
      expect(metrics.patch64x64x3!.length, 64);
      expect(metrics.patch64x64x3!.first.length, 64);
    });
  });

  group('CameraPpgSignalExtractor', () {
    test('bandpass filter + SQI + waveform analyzer estimates 78 BPM accurately', () async {
      final raw = CameraPpgSignalExtractor.generateDemoWaveform(bpm: 78.0);
      final filtered = CameraPpgSignalExtractor.bandpassFilter(raw);
      final sqi = CameraPpgSignalExtractor.computeSignalQualityIndex(filtered);

      expect(sqi, greaterThan(0.65));

      final reading = await CameraPpgSignalExtractor.instance.analyzeWaveform(
        raw,
        patientId: 'mother_ppg_test',
      );
      expect(reading.heartRateBpm, closeTo(78.0, 5.0));
      expect(reading.signalQualityIndex, greaterThan(0.65));
      expect(reading.waveformSamples, isNotEmpty);
    });
  });
}
