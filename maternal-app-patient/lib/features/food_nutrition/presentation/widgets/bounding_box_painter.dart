import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class BoundingBoxPainter extends CustomPainter {
  final ui.Image image;
  final List<Map<String, dynamic>> detections;

  BoundingBoxPainter({
    required this.image,
    required this.detections,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Scaled viewport calculation
    final double srcWidth = image.width.toDouble();
    final double srcHeight = image.height.toDouble();

    final double scale = (srcWidth / srcHeight > size.width / size.height)
        ? size.width / srcWidth
        : size.height / srcHeight;

    final double dstWidth = srcWidth * scale;
    final double dstHeight = srcHeight * scale;

    final double dx = (size.width - dstWidth) / 2;
    final double dy = (size.height - dstHeight) / 2;

    final Rect dstRect = Rect.fromLTWH(dx, dy, dstWidth, dstHeight);

    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, srcWidth, srcHeight),
      dstRect,
      Paint(),
    );

    final boxPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    for (final det in detections) {
      final Rect normalizedRect = det['rect'] as Rect;

      final double left = dx + normalizedRect.left * dstWidth;
      final double top = dy + normalizedRect.top * dstHeight;
      final double width = normalizedRect.width * dstWidth;
      final double height = normalizedRect.height * dstHeight;

      final Rect box = Rect.fromLTWH(left, top, width, height);

      // Color mapping by final detected class
      Color color = AppTheme.accentCarbs;
      final String finalClass = det['final_class'] as String;

      if (finalClass == 'Dal') {
        color = AppTheme.accentProtein;
      } else if (finalClass == 'Lemon_Rice') {
        color = AppTheme.accentCarbs;
      } else if (finalClass == 'Generic_Food') {
        color = AppTheme.accentFat;
      } else if (finalClass == 'Chapati') {
        color = AppTheme.accentCalories;
      } else if (finalClass == 'Dosa') {
        color = const Color(0xFFFFA726); // warm golden orange
      } else if (finalClass == 'Idli') {
        color = const Color(0xFF29B6F6); // soft sky blue
      }

      boxPaint.color = color;
      canvas.drawRect(box, boxPaint);

      // Label background pill
      final labelPaint = Paint()..color = color.withOpacity(0.90);
      final double pillWidth = (width).clamp(120.0, 300.0);
      canvas.drawRect(
        Rect.fromLTWH(left, top - 22, pillWidth, 22),
        labelPaint,
      );

      final double confidencePct = (det['confidence'] as double) * 100;
      textPainter.text = TextSpan(
        text: " $finalClass (${confidencePct.toInt()}%)",
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(left, top - 19));
    }
  }

  @override
  bool shouldRepaint(covariant BoundingBoxPainter oldDelegate) => true;
}
