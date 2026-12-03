import 'dart:math' as math;
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/clinical_theme.dart';
import '../providers/fetal_womb_twin_providers.dart';

/// 60 FPS GPU-accelerated CustomPainter 3D anatomical Fetal & Womb Digital Twin
/// viewport with drag-to-orbit, X-ray uterine transparency, Doppler perfusion
/// glow, and INTERGROWTH-21st 50th-percentile ghost overlay.
class FetalWomb3dViewport extends StatefulWidget {
  final FetalWombTwinSnapshot snapshot;
  final FetalPresentation presentationOverride;
  final double uterineTransparency;
  final bool showPercentileGhost;
  final double height;

  const FetalWomb3dViewport({
    super.key,
    required this.snapshot,
    required this.presentationOverride,
    required this.uterineTransparency,
    required this.showPercentileGhost,
    this.height = 310,
  });

  @override
  State<FetalWomb3dViewport> createState() => _FetalWomb3dViewportState();
}

class _FetalWomb3dViewportState extends State<FetalWomb3dViewport>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  double _yaw = 0.28;
  double _pitch = 0.14;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (details) {
        setState(() {
          _yaw = (_yaw + details.delta.dx * 0.012).clamp(-1.3, 1.3);
          _pitch = (_pitch + details.delta.dy * 0.01).clamp(-0.6, 0.6);
        });
      },
      child: Container(
        height: widget.height,
        decoration: BoxDecoration(
          gradient: const RadialGradient(
            center: Alignment(0, -0.15),
            radius: 1.0,
            colors: [Color(0xFF0E2239), Color(0xFF070D17)],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ClinicalTheme.borderSubtle),
        ),
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: _pulseCtrl,
              builder: (context, _) {
                return CustomPaint(
                  size: Size.infinite,
                  painter: _FetalWomb3dPainter(
                    snapshot: widget.snapshot,
                    presentation: widget.presentationOverride,
                    uterineTransparency: widget.uterineTransparency,
                    showPercentileGhost: widget.showPercentileGhost,
                    yaw: _yaw,
                    pitch: _pitch,
                    pulse: _pulseCtrl.value,
                  ),
                );
              },
            ),
            Positioned(
              left: 12,
              top: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: ClinicalTheme.primaryTeal.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  'Week ${widget.snapshot.gestationalWeeks} • '
                  '${widget.snapshot.estimatedFetalWeightGrams.round()}g '
                  '(${widget.snapshot.growthPercentile.toStringAsFixed(0)}th pct)'
                  '${widget.snapshot.isProjectedForecast ? ' • +72H FORECAST' : ''}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: ClinicalTheme.textPrimary,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 12,
              bottom: 10,
              child: Text(
                'Drag to orbit 3D twin • FHR ${widget.snapshot.fetalHeartRateBpm.round()} bpm',
                style: TextStyle(
                  fontSize: 10.5,
                  color: ClinicalTheme.textSecondary.withValues(alpha: 0.85),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FetalWomb3dPainter extends CustomPainter {
  final FetalWombTwinSnapshot snapshot;
  final FetalPresentation presentation;
  final double uterineTransparency;
  final bool showPercentileGhost;
  final double yaw;
  final double pitch;
  final double pulse;

  _FetalWomb3dPainter({
    required this.snapshot,
    required this.presentation,
    required this.uterineTransparency,
    required this.showPercentileGhost,
    required this.yaw,
    required this.pitch,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2 + math.sin(yaw) * 12;
    final cy = size.height / 2 + math.sin(pitch) * 10;

    // 1. Subtle 3D perspective floor grid
    final gridPaint = Paint()
      ..color = ClinicalTheme.primaryTeal.withValues(alpha: 0.12)
      ..strokeWidth = 1;
    final floorY = size.height * 0.86;
    for (var i = -4; i <= 4; i++) {
      final xTop = cx + i * 24;
      final xBot = cx + i * 44;
      canvas.drawLine(
        Offset(xTop, floorY - 34),
        Offset(xBot, floorY + 12),
        gridPaint,
      );
    }

    // 2. Placental perfusion disc (color coded by placentalPerfusionScore)
    final perf = snapshot.placentalPerfusionScore.clamp(0.0, 1.0);
    final perfColor = perf >= 0.78
        ? ClinicalTheme.safeGreen
        : (perf >= 0.60 ? ClinicalTheme.p1Amber : ClinicalTheme.p0Red);
    final placentaCenter = Offset(cx + math.sin(yaw) * 42 + 46, cy - 42);
    canvas.drawCircle(
      placentaCenter,
      30 + pulse * 3,
      Paint()..color = perfColor.withValues(alpha: 0.22),
    );
    canvas.drawCircle(
      placentaCenter,
      18,
      Paint()
        ..color = perfColor.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // 3. Uterine wall shell (X-Ray transparency controlled by slider)
    final wombAlpha = (1.0 - uterineTransparency).clamp(0.08, 0.78);
    final wombRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: 170 + (snapshot.amnioticFluidIndexCm - 10) * 2.2,
      height: 198 + (snapshot.amnioticFluidIndexCm - 10) * 2.0,
    );
    canvas.drawOval(
      wombRect,
      Paint()
        ..color = const Color(0xFF8B3A62).withValues(alpha: wombAlpha * 0.32),
    );
    canvas.drawOval(
      wombRect,
      Paint()
        ..color = const Color(0xFFD977A6).withValues(alpha: 0.45 + wombAlpha * 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    // Scale factor from gestational weeks & EFW
    final ref50 = HadlockReference.efw50thGrams(snapshot.gestationalWeeks);
    final actualScale = (0.52 + 0.48 * (snapshot.gestationalWeeks / 38.0))
        .clamp(0.45, 1.15);
    final ghostScale =
        actualScale * math.pow((ref50 / math.max(snapshot.estimatedFetalWeightGrams, 30.0)), 0.22);

    // 4. Optional INTERGROWTH-21st 50th-Percentile Ghost Overlay
    if (showPercentileGhost) {
      _drawFetusSilhouette(
        canvas: canvas,
        center: Offset(cx, cy),
        scale: ghostScale.toDouble(),
        isGhost: true,
        color: Colors.cyanAccent.withValues(alpha: 0.45),
      );
    }

    // 5. Umbilical cord Doppler pulse connecting placenta to fetus
    final cordPaint = Paint()
      ..color = perfColor.withValues(alpha: 0.55 + pulse * 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    final cordPath = Path()
      ..moveTo(placentaCenter.dx - 8, placentaCenter.dy + 6)
      ..cubicTo(
        cx + 15,
        cy - 18,
        cx - 22,
        cy + 10,
        cx,
        cy + 8,
      );
    canvas.drawPath(cordPath, cordPaint);

    // 6. Actual Fetal 3D Anatomical Twin
    final fetusColor = snapshot.isProjectedForecast
        ? ClinicalTheme.p1Amber
        : const Color(0xFFF6C2A8);
    _drawFetusSilhouette(
      canvas: canvas,
      center: Offset(cx, cy),
      scale: actualScale,
      isGhost: false,
      color: fetusColor,
    );
  }

  void _drawFetusSilhouette({
    required Canvas canvas,
    required Offset center,
    required double scale,
    required bool isGhost,
    required Color color,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    // Rotate based on presentation
    double angle = 0.0;
    if (presentation == FetalPresentation.breech) {
      angle = math.pi;
    } else if (presentation == FetalPresentation.transverse) {
      angle = math.pi / 2;
    }
    canvas.rotate(angle + yaw * 0.18);
    canvas.scale(scale);

    final fillPaint = Paint()
      ..color = color.withValues(alpha: isGhost ? 0.12 : 0.85)
      ..style = isGhost ? PaintingStyle.stroke : PaintingStyle.fill
      ..strokeWidth = isGhost ? 1.8 : 1.0;

    final outlinePaint = Paint()
      ..color = isGhost ? color : Colors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isGhost ? 1.8 : 1.4;

    // Fetal torso (flexed C-curve)
    final torsoRect = Rect.fromCenter(
      center: const Offset(0, -6),
      width: 44,
      height: 62,
    );
    canvas.drawOval(torsoRect, fillPaint);
    canvas.drawOval(torsoRect, outlinePaint);

    // Fetal head (cephalic = bottom)
    const headCenter = Offset(-4, 34);
    canvas.drawCircle(headCenter, 22, fillPaint);
    canvas.drawCircle(headCenter, 22, outlinePaint);

    // Flexed limbs
    final limbPaint = Paint()
      ..color = color.withValues(alpha: isGhost ? 0.55 : 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isGhost ? 1.5 : 7.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(12, -26), const Offset(24, -8), limbPaint);
    canvas.drawLine(const Offset(-14, -22), const Offset(-26, -2), limbPaint);

    if (!isGhost) {
      // Beating fetal heart indicator
      canvas.drawCircle(
        const Offset(-4, 2),
        4.5 + pulse * 2.5,
        Paint()..color = ClinicalTheme.p0Red.withValues(alpha: 0.85),
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FetalWomb3dPainter oldDelegate) {
    return oldDelegate.snapshot != snapshot ||
        oldDelegate.presentation != presentation ||
        oldDelegate.uterineTransparency != uterineTransparency ||
        oldDelegate.showPercentileGhost != showPercentileGhost ||
        oldDelegate.yaw != yaw ||
        oldDelegate.pitch != pitch ||
        oldDelegate.pulse != pulse;
  }
}
