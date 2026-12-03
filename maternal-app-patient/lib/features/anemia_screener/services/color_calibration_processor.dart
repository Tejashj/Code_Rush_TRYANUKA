import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:image/image.dart' as img;

/// Extracted CIELAB & white-balance metrics from a conjunctiva or nailbed ROI.
class CalibratedColorMetrics {
  final double lStar; // 0..100 lightness
  final double aStar; // green-to-red axis (higher = richer perfusion/Hb)
  final double bStar; // blue-to-yellow axis
  final double erythemaIndex;
  final bool whiteBalanceCalibrated;
  final List<List<List<double>>>? patch64x64x3; // NHWC [64][64][3] in [0,1]

  const CalibratedColorMetrics({
    required this.lStar,
    required this.aStar,
    required this.bStar,
    required this.erythemaIndex,
    required this.whiteBalanceCalibrated,
    this.patch64x64x3,
  });
}

/// Applies white-reference gain correction and converts calibrated RGB pixels
/// into CIELAB (L*, a*, b*) erythema/pallor indices for non-invasive Hb estimation.
class ColorCalibrationProcessor {
  ColorCalibrationProcessor._();

  /// Converts sRGB channels in [0, 1] to CIELAB `(L*, a*, b*)` under D65 illuminant.
  static (double lStar, double aStar, double bStar) rgbToCielab(
    double r01,
    double g01,
    double b01,
  ) {
    final r = _srgbToLinear(r01.clamp(0.0, 1.0));
    final g = _srgbToLinear(g01.clamp(0.0, 1.0));
    final b = _srgbToLinear(b01.clamp(0.0, 1.0));

    // sRGB -> XYZ (D65)
    final x = (0.4124564 * r + 0.3575761 * g + 0.1804375 * b) / 0.95047;
    final y = (0.2126729 * r + 0.7151522 * g + 0.0721750 * b) / 1.00000;
    final z = (0.0193339 * r + 0.1191920 * g + 0.9503041 * b) / 1.08883;

    final fx = _labF(x);
    final fy = _labF(y);
    final fz = _labF(z);

    final lStar = 116.0 * fy - 16.0;
    final aStar = 500.0 * (fx - fy);
    final bStar = 200.0 * (fy - fz);
    return (lStar, aStar, bStar);
  }

  /// Pure-color calibration helper (useful for unit tests and fast ROI checks).
  static CalibratedColorMetrics analyzeMeanRgb({
    required double r01,
    required double g01,
    required double b01,
    double? whiteRefR01,
    double? whiteRefG01,
    double? whiteRefB01,
  }) {
    bool calibrated = false;
    double cr = r01;
    double cg = g01;
    double cb = b01;

    if (whiteRefR01 != null &&
        whiteRefG01 != null &&
        whiteRefB01 != null &&
        whiteRefR01 > 0.25 &&
        whiteRefG01 > 0.25 &&
        whiteRefB01 > 0.25) {
      final target = (whiteRefR01 + whiteRefG01 + whiteRefB01) / 3.0;
      final gainR = (target / whiteRefR01).clamp(0.65, 1.55);
      final gainG = (target / whiteRefG01).clamp(0.65, 1.55);
      final gainB = (target / whiteRefB01).clamp(0.65, 1.55);
      cr = (r01 * gainR).clamp(0.0, 1.0);
      cg = (g01 * gainG).clamp(0.0, 1.0);
      cb = (b01 * gainB).clamp(0.0, 1.0);
      calibrated = true;
    }

    final (l, a, b) = rgbToCielab(cr, cg, cb);
    final erythema = a - 0.22 * b + (cr - cg) * 18.0;

    return CalibratedColorMetrics(
      lStar: l,
      aStar: a,
      bStar: b,
      erythemaIndex: erythema,
      whiteBalanceCalibrated: calibrated,
    );
  }

  /// Decodes camera/gallery bytes, calibrates white balance using the top-right
  /// reference box, extracts the central conjunctiva/nailbed ROI, and prepares
  /// a 64x64x3 tensor for TFLite inference.
  static CalibratedColorMetrics? processImageBytes(
    Uint8List bytes, {
    Rect roiNormalized = const Rect.fromLTWH(0.25, 0.30, 0.50, 0.40),
    Rect whiteRefNormalized = const Rect.fromLTWH(0.70, 0.06, 0.22, 0.14),
  }) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;

    final w = decoded.width;
    final h = decoded.height;

    final (wr, wg, wb) = _meanRegionRgb(decoded, whiteRefNormalized, w, h);
    final hasWhiteCard = wr > 0.55 && wg > 0.55 && wb > 0.55;

    final double gainR;
    final double gainG;
    final double gainB;
    if (hasWhiteCard) {
      final meanW = (wr + wg + wb) / 3.0;
      gainR = (meanW / wr).clamp(0.65, 1.55);
      gainG = (meanW / wg).clamp(0.65, 1.55);
      gainB = (meanW / wb).clamp(0.65, 1.55);
    } else {
      gainR = 1.0;
      gainG = 1.0;
      gainB = 1.0;
    }

    final rx = (roiNormalized.left * w).round().clamp(0, w - 1);
    final ry = (roiNormalized.top * h).round().clamp(0, h - 1);
    final rw = (roiNormalized.width * w).round().clamp(1, w - rx);
    final rh = (roiNormalized.height * h).round().clamp(1, h - ry);

    final cropped = img.copyCrop(decoded, x: rx, y: ry, width: rw, height: rh);
    final resized = img.copyResize(cropped, width: 64, height: 64);

    double sumR = 0;
    double sumG = 0;
    double sumB = 0;

    final patch = List.generate(64, (y) {
      return List.generate(64, (x) {
        final px = resized.getPixel(x, y);
        final r = ((px.r / 255.0) * gainR).clamp(0.0, 1.0);
        final g = ((px.g / 255.0) * gainG).clamp(0.0, 1.0);
        final b = ((px.b / 255.0) * gainB).clamp(0.0, 1.0);
        sumR += r;
        sumG += g;
        sumB += b;
        return [r, g, b];
      });
    });

    const total = 64 * 64;
    final meanR = sumR / total;
    final meanG = sumG / total;
    final meanB = sumB / total;
    final (l, a, b) = rgbToCielab(meanR, meanG, meanB);
    final erythema = a - 0.22 * b + (meanR - meanG) * 18.0;

    return CalibratedColorMetrics(
      lStar: l,
      aStar: a,
      bStar: b,
      erythemaIndex: erythema,
      whiteBalanceCalibrated: hasWhiteCard,
      patch64x64x3: patch,
    );
  }

  static (double, double, double) _meanRegionRgb(
    img.Image image,
    Rect normRect,
    int w,
    int h,
  ) {
    final x0 = (normRect.left * w).round().clamp(0, w - 1);
    final y0 = (normRect.top * h).round().clamp(0, h - 1);
    final x1 = ((normRect.left + normRect.width) * w).round().clamp(x0 + 1, w);
    final y1 = ((normRect.top + normRect.height) * h).round().clamp(y0 + 1, h);

    double sr = 0;
    double sg = 0;
    double sb = 0;
    int count = 0;
    for (int y = y0; y < y1; y += 2) {
      for (int x = x0; x < x1; x += 2) {
        final px = image.getPixel(x, y);
        sr += px.r / 255.0;
        sg += px.g / 255.0;
        sb += px.b / 255.0;
        count++;
      }
    }
    if (count == 0) return (0.5, 0.5, 0.5);
    return (sr / count, sg / count, sb / count);
  }

  static double _srgbToLinear(double c) =>
      c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

  static double _labF(double t) => t > 0.008856
      ? math.pow(t, 1.0 / 3.0).toDouble()
      : (7.787 * t) + (16.0 / 116.0);
}
