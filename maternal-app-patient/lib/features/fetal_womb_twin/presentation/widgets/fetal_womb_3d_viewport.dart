import 'dart:math' as math;

import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

/// Interactive 3D-projected Fetal & Womb Digital Twin viewport with
/// touch/mouse orbit rotation, zoom, X-ray uterine opacity, 3-vessel umbilical
/// flow particles, beating fetal heart, kick animation, and healthy ghost.
class FetalWomb3DViewport extends StatefulWidget {
  const FetalWomb3DViewport({
    super.key,
    required this.snapshot,
    this.uterineOpacity = 0.35,
    this.showHealthyGhost = false,
    this.height = 310,
  });

  final FetalWombTwinSnapshot snapshot;
  final double uterineOpacity;
  final bool showHealthyGhost;
  final double height;

  @override
  State<FetalWomb3DViewport> createState() => _FetalWomb3DViewportState();
}

class _FetalWomb3DViewportState extends State<FetalWomb3DViewport>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;
  double _yaw = 0.42;
  double _pitch = 0.16;
  double _zoom = 1.0;

  @override
  void initState() {
    super.initState();
    _ticker = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final perfusion = widget.snapshot.placentalPerfusionScore;
    final flowColor = perfusion >= 78
        ? const Color(0xFF10B981)
        : (perfusion >= 60
            ? const Color(0xFFF59E0B)
            : const Color(0xFFEF4444));

    return Container(
      height: widget.height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const RadialGradient(
          center: Alignment(0, -0.1),
          radius: 0.95,
          colors: [Color(0xFF0F293D), Color(0xFF07131D)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.tealAccent.withValues(alpha: 0.25)),
      ),
      child: Stack(
        children: [
          GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                _yaw += details.delta.dx * 0.012;
                _pitch = (_pitch + details.delta.dy * 0.012).clamp(-1.1, 1.1);
              });
            },
            child: AnimatedBuilder(
              animation: _ticker,
              builder: (context, _) {
                final elapsedSec = _ticker.value * 60.0;
                return CustomPaint(
                  size: Size.infinite,
                  painter: _FetalWomb3DPainter(
                    snapshot: widget.snapshot,
                    elapsedSec: elapsedSec,
                    yaw: _yaw,
                    pitch: _pitch,
                    zoom: _zoom,
                    uterineOpacity: widget.uterineOpacity,
                    showHealthyGhost: widget.showHealthyGhost,
                  ),
                );
              },
            ),
          ),
          // Top-left stage badge
          Positioned(
            left: 12,
            top: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: flowColor.withValues(alpha: 0.6)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: flowColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.snapshot.isProjectedForecast
                        ? '+72h Forecast · W${widget.snapshot.gestationalWeeks}'
                        : 'Week ${widget.snapshot.gestationalWeeks} · ${widget.snapshot.fetalPresentation.name.toUpperCase()}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Top-right zoom controls
          Positioned(
            right: 10,
            top: 10,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _viewportBtn(
                  icon: Icons.zoom_in_rounded,
                  onTap: () =>
                      setState(() => _zoom = (_zoom + 0.15).clamp(0.7, 1.8)),
                ),
                const SizedBox(width: 4),
                _viewportBtn(
                  icon: Icons.zoom_out_rounded,
                  onTap: () =>
                      setState(() => _zoom = (_zoom - 0.15).clamp(0.7, 1.8)),
                ),
                const SizedBox(width: 4),
                _viewportBtn(
                  icon: Icons.refresh_rounded,
                  onTap: () => setState(() {
                    _yaw = 0.42;
                    _pitch = 0.16;
                    _zoom = 1.0;
                  }),
                ),
              ],
            ),
          ),
          // Bottom-left orbit hint + FHR live chip
          Positioned(
            left: 12,
            bottom: 10,
            right: 12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Drag to orbit 3D womb · Perfusion ${perfusion.toStringAsFixed(0)}%',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.68),
                    fontSize: 10.5,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.pinkAccent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '♥ ${widget.snapshot.fetalHeartRateBpm.toStringAsFixed(0)} BPM',
                    style: const TextStyle(
                      color: Color(0xFFFDA4AF),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _viewportBtn({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Icon(icon, size: 17, color: Colors.white70),
        ),
      ),
    );
  }
}

class _ProjectedPoint {
  const _ProjectedPoint(this.offset, this.scale, this.depth);
  final Offset offset;
  final double scale;
  final double depth;
}

class _FetalWomb3DPainter extends CustomPainter {
  _FetalWomb3DPainter({
    required this.snapshot,
    required this.elapsedSec,
    required this.yaw,
    required this.pitch,
    required this.zoom,
    required this.uterineOpacity,
    required this.showHealthyGhost,
  });

  final FetalWombTwinSnapshot snapshot;
  final double elapsedSec;
  final double yaw;
  final double pitch;
  final double zoom;
  final double uterineOpacity;
  final bool showHealthyGhost;

  _ProjectedPoint _project(
    double x,
    double y,
    double z,
    Offset center,
    double scale,
  ) {
    final cy = math.cos(yaw);
    final sy = math.sin(yaw);
    final cp = math.cos(pitch);
    final sp = math.sin(pitch);

    final x1 = x * cy - z * sy;
    final z1 = x * sy + z * cy;
    final y2 = y * cp - z1 * sp;
    final z2 = y * sp + z1 * cp;

    final persp = 4.2 / (4.2 + z2);
    return _ProjectedPoint(
      Offset(center.dx + x1 * scale * persp, center.dy + y2 * scale * persp),
      persp,
      z2,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.52);
    final scale = math.min(size.width, size.height) * 0.34 * zoom;

    final gaNorm = (snapshot.gestationalWeeks / 38.0).clamp(0.35, 1.08);
    final isContracting =
        snapshot.uterineToneState == UterineToneState.activeContraction;
    final pulse = isContracting
        ? 1.0 - 0.055 * math.sin(elapsedSec * 2.4).abs()
        : 1.0 + 0.015 * math.sin(elapsedSec * 1.4);

    // 1. Translucent amniotic sac + uterine wall rings
    final sacPaint = Paint()
      ..color = Colors.tealAccent.withValues(alpha: uterineOpacity * 0.16)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: 1.95 * scale * pulse,
        height: 2.35 * scale * pulse,
      ),
      sacPaint,
    );

    final wallPaint = Paint()
      ..color = const Color(0xFFF472B6)
          .withValues(alpha: (uterineOpacity * 0.85).clamp(0.12, 0.85))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    for (double lat = -0.75; lat <= 0.76; lat += 0.38) {
      final r = math.cos(lat) * 1.02 * pulse;
      final y = math.sin(lat) * 1.18 * pulse;
      final path = Path();
      for (int i = 0; i <= 28; i++) {
        final theta = (i / 28) * math.pi * 2;
        final pt = _project(
          math.cos(theta) * r,
          y,
          math.sin(theta) * r,
          center,
          scale,
        );
        if (i == 0) {
          path.moveTo(pt.offset.dx, pt.offset.dy);
        } else {
          path.lineTo(pt.offset.dx, pt.offset.dy);
        }
      }
      canvas.drawPath(path, wallPaint);
    }

    // 2. Healthy Reference Ghost wireframe
    if (showHealthyGhost) {
      final ghostPaint = Paint()
        ..color = Colors.lightBlueAccent.withValues(alpha: 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      final gp = _project(0, 0, 0, center, scale);
      canvas.drawOval(
        Rect.fromCenter(
          center: gp.offset,
          width: 0.96 * scale * gp.scale,
          height: 1.38 * scale * gp.scale,
        ),
        ghostPaint,
      );
    }

    // 3. Placenta mesh (anterior-right)
    final plac = _project(0.68, -0.44, 0.22, center, scale);
    final placPaint = Paint()
      ..color = const Color(0xFFE11D48)
          .withValues(alpha: (0.35 + uterineOpacity * 0.45).clamp(0.3, 0.85))
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: plac.offset,
        width: 34 * plac.scale * zoom,
        height: 54 * plac.scale * zoom,
      ),
      placPaint,
    );

    // 4. Fetal orientation (cephalic = head down [+y in screen], breech = head up [-y])
    final double flip =
        snapshot.fetalPresentation == FetalPresentation.breech ? -1.0 : 1.0;
    final double transverseTilt =
        snapshot.fetalPresentation == FetalPresentation.transverse ? 1.0 : 0.0;

    final kickFreq = 1.4 + (snapshot.movementActivityLevel / 45.0);
    final kickAmp = 0.09 * (snapshot.movementActivityLevel / 100.0);
    final kickDelta = math.sin(elapsedSec * kickFreq) * kickAmp;

    final head = _project(
      transverseTilt * 0.42,
      (1.0 - transverseTilt) * 0.44 * flip * gaNorm,
      0.06,
      center,
      scale,
    );
    final torso = _project(
      0.0,
      0.04 * flip * gaNorm,
      0.0,
      center,
      scale,
    );
    final hip = _project(
      -transverseTilt * 0.36,
      (1.0 - transverseTilt) * -0.34 * flip * gaNorm,
      -0.05,
      center,
      scale,
    );
    final foot = _project(
      0.22 + kickDelta - transverseTilt * 0.45,
      (1.0 - transverseTilt) * -0.52 * flip * gaNorm,
      0.16,
      center,
      scale,
    );
    final hand = _project(
      0.18,
      (1.0 - transverseTilt) * 0.16 * flip * gaNorm,
      0.18,
      center,
      scale,
    );

    // 5. 3-Vessel Umbilical Cord + animated blood-flow particles
    final perf = snapshot.placentalPerfusionScore;
    final cordColor = perf >= 78
        ? const Color(0xFF10B981)
        : (perf >= 60
            ? const Color(0xFFF59E0B)
            : const Color(0xFFEF4444));
    final cordCtrl = Offset(center.dx + 32 * zoom, center.dy + 12 * zoom);
    final cordPath = Path()
      ..moveTo(plac.offset.dx, plac.offset.dy)
      ..quadraticBezierTo(
          cordCtrl.dx, cordCtrl.dy, torso.offset.dx, torso.offset.dy);
    canvas.drawPath(
      cordPath,
      Paint()
        ..color = cordColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5 * zoom
        ..strokeCap = StrokeCap.round,
    );

    final flowSpeed = 0.45 + (perf / 100.0) * 1.4;
    final particlePaint = Paint()..color = Colors.white;
    for (int i = 0; i < 4; i++) {
      final u = (elapsedSec * flowSpeed + i * 0.25) % 1.0;
      final inv = 1.0 - u;
      final px = inv * inv * plac.offset.dx +
          2 * inv * u * cordCtrl.dx +
          u * u * torso.offset.dx;
      final py = inv * inv * plac.offset.dy +
          2 * inv * u * cordCtrl.dy +
          u * u * torso.offset.dy;
      canvas.drawCircle(Offset(px, py), 2.6 * zoom, particlePaint);
    }

    // 6. Articulated 3D Fetus (scaled by BPD/HC/AC/FL)
    final bpdScale = (snapshot.biparietalDiameterMm / 85.0).clamp(0.42, 1.12);
    final acScale =
        (snapshot.abdominalCircumferenceMm / 302.0).clamp(0.42, 1.15);

    final bodyPaint = Paint()
      ..color = const Color(0xFFFDE68A).withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18 * acScale * zoom
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final limbPaint = Paint()
      ..color = const Color(0xFFFCD34D).withValues(alpha: 0.88)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9 * gaNorm * zoom
      ..strokeCap = StrokeCap.round;

    // Spine + torso
    final spinePath = Path()
      ..moveTo(head.offset.dx, head.offset.dy)
      ..quadraticBezierTo(
        torso.offset.dx - 10 * zoom,
        torso.offset.dy,
        hip.offset.dx,
        hip.offset.dy,
      );
    canvas.drawPath(spinePath, bodyPaint);

    // Arm & Leg (with kick motion)
    canvas.drawLine(torso.offset, hand.offset, limbPaint);
    canvas.drawLine(hip.offset, foot.offset, limbPaint);

    // Head sphere
    final headRadius = 21 * bpdScale * head.scale * zoom;
    canvas.drawCircle(
      head.offset,
      headRadius,
      Paint()
        ..color = const Color(0xFFFEF3C7).withValues(alpha: 0.94)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      head.offset,
      headRadius,
      Paint()
        ..color = const Color(0xFFF59E0B).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // 7. Beating Fetal Heart synced to FHR BPM
    final bpmHz = snapshot.fetalHeartRateBpm / 60.0;
    final beat =
        1.0 + 0.42 * math.pow(math.max(0.0, math.sin(elapsedSec * math.pi * 2 * bpmHz)), 4);
    final heartPos = Offset(torso.offset.dx + 4 * zoom, torso.offset.dy);
    canvas.drawCircle(
      heartPos,
      7.5 * beat * zoom,
      Paint()..color = const Color(0xFFFB7185).withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      heartPos,
      4.5 * beat * zoom,
      Paint()..color = const Color(0xFFF43F5E),
    );
  }

  @override
  bool shouldRepaint(covariant _FetalWomb3DPainter oldDelegate) => true;
}
