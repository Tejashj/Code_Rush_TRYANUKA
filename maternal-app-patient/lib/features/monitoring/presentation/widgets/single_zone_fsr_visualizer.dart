import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

/// Renders a single fixed, configurable FSR sensor marker inside an abdominal
/// silhouette. Transitions from Green (`fsr_pressed == false`) to a Red radial
/// glow (`fsr_pressed == true`). Never renders multi-zone heatmaps.
class SingleZoneFsrVisualizer extends StatelessWidget {
  const SingleZoneFsrVisualizer({
    super.key,
    required this.fsrPressed,
    required this.fsrLevel,
    this.sensorPosition = const Offset(0.50, 0.62),
  });

  final bool fsrPressed;
  final int fsrLevel;
  final Offset sensorPosition;

  @override
  Widget build(BuildContext context) {
    final statusText = fsrPressed
        ? 'Pressure detected at sensor location ($fsrLevel%)'
        : 'No pressure detected';
    final statusColor =
        fsrPressed ? AppColors.riskCriticalP0 : AppColors.riskNormal;

    return Column(
      children: [
        SizedBox(
          width: 180,
          height: 180,
          child: CustomPaint(
            painter: _SingleZoneAbdomenPainter(
              fsrPressed: fsrPressed,
              fsrLevel: fsrLevel,
              sensorPosition: sensorPosition,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            statusText,
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class _SingleZoneAbdomenPainter extends CustomPainter {
  const _SingleZoneAbdomenPainter({
    required this.fsrPressed,
    required this.fsrLevel,
    required this.sensorPosition,
  });

  final bool fsrPressed;
  final int fsrLevel;
  final Offset sensorPosition;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.54);
    final abdomenRect = Rect.fromCenter(
      center: center,
      width: size.width * 0.74,
      height: size.height * 0.78,
    );

    final fillPaint = Paint()
      ..color = AppColors.accentLight.withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;
    final outlinePaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    canvas.drawOval(abdomenRect, fillPaint);
    canvas.drawOval(abdomenRect, outlinePaint);

    // Fixed single-zone FSR marker
    final marker = Offset(
      size.width * sensorPosition.dx.clamp(0.1, 0.9),
      size.height * sensorPosition.dy.clamp(0.1, 0.9),
    );

    if (fsrPressed) {
      final norm = (fsrLevel / 100.0).clamp(0.2, 1.0);
      final glowRadius = 22.0 + (22.0 * norm);
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.riskCriticalP0.withValues(alpha: 0.85),
            AppColors.riskCriticalP0.withValues(alpha: 0.25),
            AppColors.riskCriticalP0.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: marker, radius: glowRadius));
      canvas.drawCircle(marker, glowRadius, glowPaint);
    }

    final dotPaint = Paint()
      ..color = fsrPressed ? AppColors.riskCriticalP0 : AppColors.riskNormal
      ..style = PaintingStyle.fill;
    canvas.drawCircle(marker, 10, dotPaint);

    final ringPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(marker, 10, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _SingleZoneAbdomenPainter oldDelegate) {
    return oldDelegate.fsrPressed != fsrPressed ||
        oldDelegate.fsrLevel != fsrLevel ||
        oldDelegate.sensorPosition != sensorPosition;
  }
}
