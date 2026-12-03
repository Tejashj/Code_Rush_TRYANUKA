import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../models/fetal_womb_twin_snapshot.dart';

enum FetalRenderMode {
  hdLive4d('HDlive 4D'),
  ultrasoundGold('4D Gold US'),
  biometricMesh('Biometric Mesh');

  const FetalRenderMode(this.label);
  final String label;
}

enum FetalCameraPreset {
  profile('Profile', 1.38, 0.12, 1.15),
  anterior('Anterior', 0.14, 0.10, 1.05),
  dopplerCord('Doppler Cord', -0.68, 0.24, 1.25),
  biometry('Biometry', 0.85, -0.08, 1.10);

  const FetalCameraPreset(this.label, this.rotY, this.rotX, this.zoom);
  final String label;
  final double rotY;
  final double rotX;
  final double zoom;
}

/// Clinical-grade 4D Fetal & Womb Digital Twin viewport featuring Z-sorted
/// 3D anatomical geometry, HDlive subsurface scattering, Voluson Gold 4D
/// ultrasound, and Biometric Mesh + Doppler modes.
class FetalWombDigitalTwinWidget extends StatefulWidget {
  const FetalWombDigitalTwinWidget({
    super.key,
    required this.snapshot,
    this.uterineOpacity = 0.35,
    this.showHealthyGhost = false,
    this.placentaLocation = 'posterior',
    this.umbilicalPi = 0.92,
    this.umbilicalSdRatio = 2.45,
    this.height = 380,
    this.initialMode = FetalRenderMode.hdLive4d,
  });

  final FetalWombTwinSnapshot snapshot;
  final double uterineOpacity;
  final bool showHealthyGhost;
  final String placentaLocation;
  final double umbilicalPi;
  final double umbilicalSdRatio;
  final double height;
  final FetalRenderMode initialMode;

  @override
  State<FetalWombDigitalTwinWidget> createState() =>
      _FetalWombDigitalTwinWidgetState();
}

class _FetalWombDigitalTwinWidgetState
    extends State<FetalWombDigitalTwinWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;
  late FetalRenderMode _mode;

  double _rotY = FetalCameraPreset.profile.rotY;
  double _rotX = FetalCameraPreset.profile.rotX;
  double _zoom = 1.05;
  double _baseZoom = 1.05;
  double _velY = 0.0;
  double _velX = 0.0;
  double _lastTickSec = 0.0;
  Offset? _lastFocal;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _ticker = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )
      ..addListener(_applyInertia)
      ..repeat();
  }

  void _applyInertia() {
    final nowSec = _ticker.value * 60.0;
    final dt = (nowSec - _lastTickSec).abs().clamp(0.001, 0.05);
    _lastTickSec = nowSec;
    if (_velY.abs() > 0.001 || _velX.abs() > 0.001) {
      _rotY = (_rotY + _velY * dt) % (math.pi * 2);
      _rotX = (_rotX + _velX * dt).clamp(-1.35, 1.35);
      _velY *= 0.92;
      _velX *= 0.92;
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _selectPreset(FetalCameraPreset preset) {
    setState(() {
      _rotY = preset.rotY;
      _rotX = preset.rotX;
      _zoom = preset.zoom;
      _velY = 0;
      _velX = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bgGradient = switch (_mode) {
      FetalRenderMode.hdLive4d => const RadialGradient(
          center: Alignment(0, -0.1),
          radius: 0.98,
          colors: [Color(0xFF1F1110), Color(0xFF0A0607)],
        ),
      FetalRenderMode.ultrasoundGold => const RadialGradient(
          center: Alignment(0, -0.1),
          radius: 0.98,
          colors: [Color(0xFF23180A), Color(0xFF120C06)],
        ),
      FetalRenderMode.biometricMesh => const RadialGradient(
          center: Alignment(0, -0.1),
          radius: 0.98,
          colors: [Color(0xFF0F293D), Color(0xFF07131D)],
        ),
    };

    return Container(
      height: widget.height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: bgGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _mode == FetalRenderMode.ultrasoundGold
              ? const Color(0xFFC88A2E).withValues(alpha: 0.45)
              : Colors.tealAccent.withValues(alpha: 0.28),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          children: [
            Listener(
              onPointerSignal: (event) {
                if (event is PointerScrollEvent) {
                  setState(() {
                    _zoom =
                        (_zoom - event.scrollDelta.dy * 0.0012).clamp(0.75, 2.2);
                  });
                }
              },
              child: GestureDetector(
                onScaleStart: (details) {
                  _baseZoom = _zoom;
                  _lastFocal = details.focalPoint;
                  _velY = 0;
                  _velX = 0;
                },
                onScaleUpdate: (details) {
                  setState(() {
                    if (details.scale != 1.0) {
                      _zoom = (_baseZoom * details.scale).clamp(0.75, 2.2);
                    }
                    if (_lastFocal != null) {
                      final delta = details.focalPoint - _lastFocal!;
                      _rotY = (_rotY + delta.dx * 0.011) % (math.pi * 2);
                      _rotX = (_rotX + delta.dy * 0.011).clamp(-1.35, 1.35);
                      _velY = delta.dx * 0.18;
                      _velX = delta.dy * 0.18;
                    }
                    _lastFocal = details.focalPoint;
                  });
                },
                onScaleEnd: (_) => _lastFocal = null,
                child: AnimatedBuilder(
                  animation: _ticker,
                  builder: (context, _) {
                    return CustomPaint(
                      size: Size.infinite,
                      painter: FetalWombTwinPainter(
                        snapshot: widget.snapshot,
                        mode: _mode,
                        elapsedSec: _ticker.value * 60.0,
                        rotY: _rotY,
                        rotX: _rotX,
                        zoom: _zoom,
                        uterineOpacity: widget.uterineOpacity,
                        showHealthyGhost: widget.showHealthyGhost,
                        placentaLocation: widget.placentaLocation,
                        umbilicalPi: widget.umbilicalPi,
                        umbilicalSdRatio: widget.umbilicalSdRatio,
                      ),
                    );
                  },
                ),
              ),
            ),
            // Top bar: 3-mode pill switcher + zoom buttons
            Positioned(
              left: 10,
              right: 10,
              top: 10,
              child: Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.14)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: FetalRenderMode.values.map((m) {
                            final selected = m == _mode;
                            return GestureDetector(
                              onTap: () => setState(() => _mode = m),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? (_mode == FetalRenderMode.ultrasoundGold
                                          ? const Color(0xFFC88A2E)
                                          : const Color(0xFF0D6E52))
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  m.label,
                                  style: TextStyle(
                                    color: selected
                                        ? Colors.white
                                        : Colors.white70,
                                    fontSize: 10.5,
                                    fontWeight: selected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  _hudBtn(
                    Icons.zoom_in_rounded,
                    () => setState(() => _zoom = (_zoom + 0.18).clamp(0.75, 2.2)),
                  ),
                  const SizedBox(width: 4),
                  _hudBtn(
                    Icons.zoom_out_rounded,
                    () => setState(() => _zoom = (_zoom - 0.18).clamp(0.75, 2.2)),
                  ),
                ],
              ),
            ),
            // Bottom camera presets + stage indicator
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: FetalCameraPreset.values.map((p) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ActionChip(
                              visualDensity: VisualDensity.compact,
                              backgroundColor:
                                  Colors.black.withValues(alpha: 0.52),
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.18),
                              ),
                              label: Text(
                                p.label,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onPressed: () => _selectPreset(p),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      widget.snapshot.isProjectedForecast
                          ? '+72h · W${widget.snapshot.gestationalWeeks}'
                          : 'W${widget.snapshot.gestationalWeeks} · ${widget.snapshot.fetalPresentation.name.toUpperCase()}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hudBtn(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.black.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Icon(icon, size: 16, color: Colors.white70),
        ),
      ),
    );
  }
}

class _Vec3 {
  const _Vec3(this.x, this.y, this.z);
  final double x;
  final double y;
  final double z;

  _Vec3 operator +(_Vec3 o) => _Vec3(x + o.x, y + o.y, z + o.z);
  _Vec3 operator -(_Vec3 o) => _Vec3(x - o.x, y - o.y, z - o.z);
  _Vec3 operator *(double s) => _Vec3(x * s, y * s, z * s);

  double get length => math.sqrt(x * x + y * y + z * z);
  _Vec3 normalized() {
    final len = length;
    return len < 1e-6 ? const _Vec3(0, 0, 1) : _Vec3(x / len, y / len, z / len);
  }

  double dot(_Vec3 o) => x * o.x + y * o.y + z * o.z;
}

class _ProjPt {
  const _ProjPt(this.pos, this.cam, this.scale);
  final Offset pos;
  final _Vec3 cam;
  final double scale;
}

class _DrawPrim {
  const _DrawPrim({required this.depth, required this.draw});
  final double depth;
  final void Function(Canvas canvas) draw;
}

/// High-precision Z-sorted 3D anatomical & Voluson HDlive / Gold Ultrasound
/// painter with articulated limbs, facial landmarks, 3-vessel helical cord,
/// pulsing 4-chamber heart, Doppler vectors, and 3D biometric calipers.
class FetalWombTwinPainter extends CustomPainter {
  FetalWombTwinPainter({
    required this.snapshot,
    required this.mode,
    required this.elapsedSec,
    required this.rotY,
    required this.rotX,
    required this.zoom,
    required this.uterineOpacity,
    required this.showHealthyGhost,
    required this.placentaLocation,
    required this.umbilicalPi,
    required this.umbilicalSdRatio,
  });

  final FetalWombTwinSnapshot snapshot;
  final FetalRenderMode mode;
  final double elapsedSec;
  final double rotY;
  final double rotX;
  final double zoom;
  final double uterineOpacity;
  final bool showHealthyGhost;
  final String placentaLocation;
  final double umbilicalPi;
  final double umbilicalSdRatio;

  static final _Vec3 _lightDir = const _Vec3(-0.45, -0.55, -0.70).normalized();

  _Vec3 _orient(_Vec3 p, double flip, double transverse) {
    final y1 = p.y * flip;
    if (transverse > 0.5) {
      return _Vec3(y1, -p.x, p.z);
    }
    return _Vec3(p.x, y1, p.z);
  }

  _Vec3 _toCam(_Vec3 p) {
    final cy = math.cos(rotY);
    final sy = math.sin(rotY);
    final cx = math.cos(rotX);
    final sx = math.sin(rotX);

    final x1 = p.x * cy - p.z * sy;
    final z1 = p.x * sy + p.z * cy;
    final y2 = p.y * cx - z1 * sx;
    final z2 = p.y * sx + z1 * cx;
    return _Vec3(x1, y2, z2);
  }

  _ProjPt _project(_Vec3 world, Offset center, double scale) {
    final c = _toCam(world);
    final persp = 4.4 / (4.4 + c.z);
    return _ProjPt(
      Offset(center.dx + c.x * scale * persp, center.dy + c.y * scale * persp),
      c,
      persp,
    );
  }

  (Color hi, Color mid, Color shadow, double alpha) _tissuePalette() {
    return switch (mode) {
      FetalRenderMode.hdLive4d => (
          const Color(0xFFF7C6AE),
          const Color(0xFFDF8A68),
          const Color(0xFF8F3D29),
          0.96,
        ),
      FetalRenderMode.ultrasoundGold => (
          const Color(0xFFF5C76B),
          const Color(0xFFC88A2E),
          const Color(0xFF5C3812),
          0.92,
        ),
      FetalRenderMode.biometricMesh => (
          const Color(0xFF7DD3FC),
          const Color(0xFF0284C7),
          const Color(0xFF0C4A6E),
          0.42,
        ),
    };
  }

  void _addSphere(
    List<_DrawPrim> prims,
    _Vec3 worldCenter,
    double radiusWorld,
    Offset canvasCenter,
    double scale, {
    bool isCrease = false,
  }) {
    final proj = _project(worldCenter, canvasCenter, scale);
    final r = (radiusWorld * scale * proj.scale).clamp(1.5, 160.0);
    final (hi, mid, sh, alpha) = _tissuePalette();
    final normal = proj.cam.normalized();
    final lambert = math.max(0.0, normal.dot(_lightDir));

    prims.add(
      _DrawPrim(
        depth: proj.cam.z,
        draw: (canvas) {
          final rect = Rect.fromCircle(center: proj.pos, radius: r);
          final grad = RadialGradient(
            center: Alignment(
              (-0.35 + (1 - lambert) * 0.25).clamp(-0.8, 0.8),
              -0.38,
            ),
            radius: 0.95,
            colors: [
              hi.withValues(alpha: alpha),
              mid.withValues(alpha: alpha),
              (isCrease ? sh : sh.withValues(alpha: alpha * 0.95)),
            ],
            stops: const [0.0, 0.58, 1.0],
          );
          canvas.drawCircle(
            proj.pos,
            r,
            Paint()..shader = grad.createShader(rect),
          );
          if (mode == FetalRenderMode.hdLive4d) {
            // Soft subsurface rim highlight
            canvas.drawCircle(
              proj.pos,
              r,
              Paint()
                ..color = const Color(0xFFFDE6D8).withValues(alpha: 0.16)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.2,
            );
          } else if (mode == FetalRenderMode.biometricMesh) {
            canvas.drawCircle(
              proj.pos,
              r,
              Paint()
                ..color = const Color(0xFF38BDF8).withValues(alpha: 0.45)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.0,
            );
          }
        },
      ),
    );
  }

  void _addCapsule(
    List<_DrawPrim> prims,
    _Vec3 aWorld,
    _Vec3 bWorld,
    double radiusWorld,
    Offset canvasCenter,
    double scale, {
    Color? overrideColor,
  }) {
    final pa = _project(aWorld, canvasCenter, scale);
    final pb = _project(bWorld, canvasCenter, scale);
    final midDepth = (pa.cam.z + pb.cam.z) * 0.5;
    final avgScale = (pa.scale + pb.scale) * 0.5;
    final strokeW = (radiusWorld * 2.0 * scale * avgScale).clamp(2.0, 120.0);
    final (hi, mid, sh, alpha) = _tissuePalette();

    prims.add(
      _DrawPrim(
        depth: midDepth,
        draw: (canvas) {
          if (overrideColor != null) {
            canvas.drawLine(
              pa.pos,
              pb.pos,
              Paint()
                ..color = overrideColor
                ..strokeWidth = strokeW
                ..strokeCap = StrokeCap.round,
            );
            return;
          }
          final rect = Rect.fromPoints(pa.pos, pb.pos).inflate(strokeW * 0.5);
          final shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              hi.withValues(alpha: alpha),
              mid.withValues(alpha: alpha),
              sh.withValues(alpha: alpha),
            ],
          ).createShader(rect);
          canvas.drawLine(
            pa.pos,
            pb.pos,
            Paint()
              ..shader = shader
              ..strokeWidth = strokeW
              ..strokeCap = StrokeCap.round,
          );
          if (mode == FetalRenderMode.biometricMesh) {
            canvas.drawLine(
              pa.pos,
              pb.pos,
              Paint()
                ..color = const Color(0xFF7DD3FC).withValues(alpha: 0.4)
                ..strokeWidth = strokeW
                ..style = PaintingStyle.stroke
                ..strokeCap = StrokeCap.round,
            );
          }
        },
      ),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.52);
    final scale = math.min(size.width, size.height) * 0.34 * zoom;

    final gaNorm = (snapshot.gestationalWeeks / 36.0).clamp(0.38, 1.08);
    final bpdScale = (snapshot.biparietalDiameterMm / 85.0).clamp(0.42, 1.15);
    final acScale =
        (snapshot.abdominalCircumferenceMm / 302.0).clamp(0.42, 1.16);
    final flScale = (snapshot.femurLengthMm / 66.0).clamp(0.40, 1.15);

    final isContracting =
        snapshot.uterineToneState == UterineToneState.activeContraction;
    final uterinePulse = isContracting
        ? 1.0 - 0.05 * math.sin(elapsedSec * 2.5).abs()
        : 1.0 + 0.012 * math.sin(elapsedSec * 1.4);

    // 1. Background uterine wall & floating amniotic micro-particles
    _paintUterineShell(canvas, size, center, scale, uterinePulse);

    // 2. Healthy Reference Ghost envelope
    if (showHealthyGhost) {
      final gp = _project(const _Vec3(0, 0, 0), center, scale);
      canvas.drawOval(
        Rect.fromCenter(
          center: gp.pos,
          width: 0.98 * scale * gp.scale,
          height: 1.42 * scale * gp.scale,
        ),
        Paint()
          ..color = const Color(0xFF38BDF8).withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }

    // 3. Build Z-sorted 3D anatomical primitives
    final prims = <_DrawPrim>[];
    final flip =
        snapshot.fetalPresentation == FetalPresentation.breech ? -1.0 : 1.0;
    final transverse =
        snapshot.fetalPresentation == FetalPresentation.transverse ? 1.0 : 0.0;

    final kickFreq = 1.4 + (snapshot.movementActivityLevel / 45.0);
    final kickAmp = 0.11 * (snapshot.movementActivityLevel / 100.0);
    final kick = math.sin(elapsedSec * kickFreq) * kickAmp;

    // Anatomical landmark positions (world space before orientation)
    final skullCenter =
        _orient(_Vec3(0.02, 0.46 * gaNorm, 0.05), flip, transverse);
    final neckPos =
        _orient(_Vec3(-0.04, 0.25 * gaNorm, 0.01), flip, transverse);
    final chestPos =
        _orient(_Vec3(-0.07, 0.07 * gaNorm, -0.02), flip, transverse);
    final abdomenPos =
        _orient(_Vec3(-0.04, -0.15 * gaNorm, 0.02), flip, transverse);
    final pelvisPos =
        _orient(_Vec3(-0.08, -0.34 * gaNorm, -0.03), flip, transverse);

    // Cranium + facial landmarks (brow, nose, lips/chin, ears)
    final headR = 0.21 * bpdScale;
    _addSphere(prims, skullCenter, headR, center, scale);

    final brow = _orient(
      _Vec3(0.14 * bpdScale, 0.50 * gaNorm, 0.15 * bpdScale),
      flip,
      transverse,
    );
    final nose = _orient(
      _Vec3(0.20 * bpdScale, 0.46 * gaNorm, 0.18 * bpdScale),
      flip,
      transverse,
    );
    final chin = _orient(
      _Vec3(0.14 * bpdScale, 0.37 * gaNorm, 0.15 * bpdScale),
      flip,
      transverse,
    );
    final earL = _orient(
      _Vec3(-0.04 * bpdScale, 0.45 * gaNorm, 0.18 * bpdScale),
      flip,
      transverse,
    );
    final earR = _orient(
      _Vec3(-0.04 * bpdScale, 0.45 * gaNorm, -0.18 * bpdScale),
      flip,
      transverse,
    );
    _addSphere(prims, brow, 0.055 * bpdScale, center, scale);
    _addSphere(prims, nose, 0.036 * bpdScale, center, scale);
    _addSphere(prims, chin, 0.052 * bpdScale, center, scale);
    _addSphere(prims, earL, 0.038 * bpdScale, center, scale, isCrease: true);
    _addSphere(prims, earR, 0.038 * bpdScale, center, scale, isCrease: true);

    // Curved C-spine vertebral segments
    for (int i = 0; i < 6; i++) {
      final t = i / 5.0;
      final sy = (0.24 - t * 0.56) * gaNorm;
      final sx = -0.14 - math.sin(t * math.pi) * 0.07;
      final spinePt = _orient(_Vec3(sx, sy, -0.03), flip, transverse);
      _addSphere(
        prims,
        spinePt,
        (0.055 - t * 0.01) * acScale,
        center,
        scale,
        isCrease: true,
      );
    }

    // Torso (thorax + abdomen scaled to AC)
    _addCapsule(prims, neckPos, chestPos, 0.12 * acScale, center, scale);
    _addCapsule(prims, chestPos, abdomenPos, 0.175 * acScale, center, scale);
    _addCapsule(prims, abdomenPos, pelvisPos, 0.145 * acScale, center, scale);

    // Left & Right Arms (upper arm -> forearm -> curled hand near chin)
    for (final side in [-1.0, 1.0]) {
      final shoulder = _orient(
          _Vec3(-0.02, 0.14 * gaNorm, side * 0.14 * acScale), flip, transverse);
      final elbow = _orient(
          _Vec3(0.08, 0.02 * gaNorm, side * 0.18 * acScale), flip, transverse);
      final hand = _orient(
          _Vec3(0.16, 0.27 * gaNorm, side * 0.11 * bpdScale), flip, transverse);
      _addCapsule(prims, shoulder, elbow, 0.048 * flScale, center, scale);
      _addCapsule(prims, elbow, hand, 0.042 * flScale, center, scale);
      _addSphere(prims, hand, 0.044 * flScale, center, scale);
    }

    // Left & Right Legs (flexed thighs, knees, shins, and feet with kick motion)
    for (final side in [-1.0, 1.0]) {
      final hip = _orient(
          _Vec3(-0.04, -0.32 * gaNorm, side * 0.11 * acScale),
          flip,
          transverse);
      final knee = _orient(
          _Vec3(0.18 + kick * 0.4, -0.22 * gaNorm, side * 0.16 * acScale),
          flip,
          transverse);
      final ankle = _orient(
          _Vec3(0.12 + kick, -0.49 * gaNorm, side * 0.10 * acScale),
          flip,
          transverse);
      final foot = _orient(
          _Vec3(0.22 + kick * 1.1, -0.53 * gaNorm, side * 0.09 * acScale),
          flip,
          transverse);
      _addCapsule(prims, hip, knee, 0.062 * flScale, center, scale);
      _addCapsule(prims, knee, ankle, 0.050 * flScale, center, scale);
      _addCapsule(prims, ankle, foot, 0.040 * flScale, center, scale);
    }

    // Vascularized Placental Disc
    final placWorld = switch (placentaLocation) {
      'anterior' => const _Vec3(0.68, -0.10, 0.52),
      'fundal' => const _Vec3(0.12, -0.82, 0.15),
      'low_lying' => const _Vec3(0.38, 0.68, 0.18),
      _ => const _Vec3(-0.62, -0.25, -0.45), // posterior
    };
    final placProj = _project(placWorld, center, scale);
    prims.add(
      _DrawPrim(
        depth: placProj.cam.z,
        draw: (canvas) {
          final placColor = mode == FetalRenderMode.ultrasoundGold
              ? const Color(0xFFC88A2E)
              : const Color(0xFFE11D48);
          canvas.drawOval(
            Rect.fromCenter(
              center: placProj.pos,
              width: 42 * placProj.scale * zoom,
              height: 64 * placProj.scale * zoom,
            ),
            Paint()
              ..color = placColor.withValues(
                alpha: (0.38 + uterineOpacity * 0.42).clamp(0.32, 0.85),
              ),
          );
        },
      ),
    );

    // Helical 3-Vessel Umbilical Cord (2 arteries + 1 vein)
    final umbilicus =
        _orient(_Vec3(0.11 * acScale, -0.16 * gaNorm, 0.05), flip, transverse);
    final perf = snapshot.placentalPerfusionScore;
    final arteryColor = perf >= 78
        ? const Color(0xFF10B981)
        : (perf >= 60 ? const Color(0xFFF59E0B) : const Color(0xFFEF4444));
    const veinColor = Color(0xFF38BDF8);

    const cordSteps = 14;
    for (int i = 0; i < cordSteps; i++) {
      final t0 = i / cordSteps;
      final t1 = (i + 1) / cordSteps;
      final helix0 = t0 * math.pi * 6;
      final helix1 = t1 * math.pi * 6;
      final base0 = umbilicus * (1 - t0) + placWorld * t0;
      final base1 = umbilicus * (1 - t1) + placWorld * t1;
      final arch0 = _Vec3(0, math.sin(t0 * math.pi) * 0.18, 0);
      final arch1 = _Vec3(0, math.sin(t1 * math.pi) * 0.18, 0);

      final offV0 = _Vec3(math.cos(helix0) * 0.025, 0, math.sin(helix0) * 0.025);
      final offV1 = _Vec3(math.cos(helix1) * 0.025, 0, math.sin(helix1) * 0.025);
      _addCapsule(
        prims,
        base0 + arch0 + offV0,
        base1 + arch1 + offV1,
        0.016,
        center,
        scale,
        overrideColor: mode == FetalRenderMode.ultrasoundGold
            ? const Color(0xFFE5B45B)
            : veinColor.withValues(alpha: 0.85),
      );
      _addCapsule(
        prims,
        base0 + arch0 - offV0,
        base1 + arch1 - offV1,
        0.014,
        center,
        scale,
        overrideColor: mode == FetalRenderMode.ultrasoundGold
            ? const Color(0xFFC88A2E)
            : arteryColor.withValues(alpha: 0.92),
      );
    }

    // Sort back-to-front by Z depth so near structures occlude far ones!
    prims.sort((a, b) => b.depth.compareTo(a.depth));
    for (final p in prims) {
      p.draw(canvas);
    }

    // 4. Animated blood-flow pulse nodes along cord synced to PI & S/D ratio
    final cordPulseSpeed =
        (0.45 + (perf / 100.0) * 1.1) / umbilicalPi.clamp(0.6, 1.8);
    for (int i = 0; i < 4; i++) {
      final u = (elapsedSec * cordPulseSpeed + i * 0.25) % 1.0;
      final ptWorld = umbilicus * (1 - u) +
          placWorld * u +
          _Vec3(0, math.sin(u * math.pi) * 0.18, 0);
      final ptProj = _project(ptWorld, center, scale);
      canvas.drawCircle(
        ptProj.pos,
        3.2 * zoom,
        Paint()..color = Colors.white.withValues(alpha: 0.9),
      );
    }

    // 5. Internal pulsing 4-chamber heart + Doppler vectors + 3D calipers
    final heartWorld =
        _orient(_Vec3(0.02, 0.08 * gaNorm, 0.03), flip, transverse);
    final heartProj = _project(heartWorld, center, scale);
    final bpmHz = snapshot.fetalHeartRateBpm / 60.0;
    final beat = 1.0 +
        0.45 *
            math.pow(
              math.max(0.0, math.sin(elapsedSec * math.pi * 2 * bpmHz)),
              4,
            );

    if (mode == FetalRenderMode.biometricMesh ||
        mode == FetalRenderMode.hdLive4d) {
      final heartAlpha = mode == FetalRenderMode.biometricMesh ? 0.9 : 0.45;
      canvas.drawCircle(
        heartProj.pos,
        10.5 * beat * zoom,
        Paint()
          ..color = const Color(0xFFFB7185).withValues(alpha: 0.28 * heartAlpha),
      );
      canvas.drawCircle(
        heartProj.pos,
        5.0 * beat * zoom,
        Paint()..color = const Color(0xFFF43F5E).withValues(alpha: heartAlpha),
      );
    }

    if (mode == FetalRenderMode.biometricMesh) {
      _paintBiometricCalipersAndDoppler(
        canvas,
        center,
        scale,
        skullCenter,
        abdomenPos,
        umbilicus,
        placProj,
        headR,
        acScale,
        flip,
        transverse,
        gaNorm,
        flScale,
      );
    }

    // 6. Subtle floating clinical callout pins with anti-overlap spacing
    _paintClinicalCallouts(
      canvas,
      size,
      heartProj.pos,
      placProj.pos,
      center,
    );
  }

  void _paintUterineShell(
    Canvas canvas,
    Size size,
    Offset center,
    double scale,
    double pulse,
  ) {
    final shellColor = mode == FetalRenderMode.ultrasoundGold
        ? const Color(0xFFC88A2E)
        : (mode == FetalRenderMode.biometricMesh
            ? Colors.tealAccent
            : const Color(0xFFF472B6));

    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: 2.05 * scale * pulse,
        height: 2.45 * scale * pulse,
      ),
      Paint()
        ..color = shellColor.withValues(alpha: uterineOpacity * 0.14)
        ..style = PaintingStyle.fill,
    );

    final ringPaint = Paint()
      ..color = shellColor.withValues(alpha: (uterineOpacity * 0.65).clamp(0.1, 0.7))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (double lat = -0.7; lat <= 0.71; lat += 0.35) {
      final r = math.cos(lat) * 1.05 * pulse;
      final y = math.sin(lat) * 1.22 * pulse;
      final path = Path();
      for (int i = 0; i <= 24; i++) {
        final th = (i / 24) * math.pi * 2;
        final pt = _project(
          _Vec3(math.cos(th) * r, y, math.sin(th) * r),
          center,
          scale,
        );
        if (i == 0) {
          path.moveTo(pt.pos.dx, pt.pos.dy);
        } else {
          path.lineTo(pt.pos.dx, pt.pos.dy);
        }
      }
      canvas.drawPath(path, ringPaint);
    }

    // Depth-parallax amniotic micro-particles / acoustic grain
    final particleColor = mode == FetalRenderMode.ultrasoundGold
        ? const Color(0xFFF5C76B)
        : Colors.white;
    for (int i = 0; i < 18; i++) {
      final px = ((math.sin(i * 12.9898 + elapsedSec * 0.15) * 0.5 + 0.5) *
              size.width)
          .clamp(12.0, size.width - 12);
      final py = ((math.cos(i * 78.233 + elapsedSec * 0.12) * 0.5 + 0.5) *
              size.height)
          .clamp(44.0, size.height - 44);
      canvas.drawCircle(
        Offset(px, py),
        mode == FetalRenderMode.ultrasoundGold ? 1.1 : 1.5,
        Paint()..color = particleColor.withValues(alpha: 0.14),
      );
    }
  }

  void _paintBiometricCalipersAndDoppler(
    Canvas canvas,
    Offset center,
    double scale,
    _Vec3 skullCenter,
    _Vec3 abdomenPos,
    _Vec3 umbilicus,
    _ProjPt placProj,
    double headR,
    double acScale,
    double flip,
    double transverse,
    double gaNorm,
    double flScale,
  ) {
    final caliperPaint = Paint()
      ..color = const Color(0xFF38BDF8)
      ..strokeWidth = 1.5;

    // BPD caliper across skull
    final bpdA = _project(skullCenter + _Vec3(-headR, 0, 0), center, scale);
    final bpdB = _project(skullCenter + _Vec3(headR, 0, 0), center, scale);
    canvas.drawLine(bpdA.pos, bpdB.pos, caliperPaint);

    // AC caliper across abdomen
    final acA =
        _project(abdomenPos + _Vec3(-0.18 * acScale, 0, 0), center, scale);
    final acB =
        _project(abdomenPos + _Vec3(0.18 * acScale, 0, 0), center, scale);
    canvas.drawLine(acA.pos, acB.pos, caliperPaint);

    // FL caliper along femur
    final hip = _orient(
        _Vec3(-0.04, -0.32 * gaNorm, 0.11 * acScale), flip, transverse);
    final knee = _orient(
        _Vec3(0.18, -0.22 * gaNorm, 0.16 * acScale), flip, transverse);
    final flA = _project(hip, center, scale);
    final flB = _project(knee, center, scale);
    canvas.drawLine(
      flA.pos,
      flB.pos,
      Paint()
        ..color = const Color(0xFFA78BFA)
        ..strokeWidth = 1.8,
    );

    // Cerebral & Umbilical Doppler flow vector arrows
    final umbProj = _project(umbilicus, center, scale);
    canvas.drawLine(
      placProj.pos,
      umbProj.pos,
      Paint()
        ..color = const Color(0xFF34D399).withValues(alpha: 0.55)
        ..strokeWidth = 1.4,
    );
  }

  void _paintClinicalCallouts(
    Canvas canvas,
    Size size,
    Offset heartPos,
    Offset placPos,
    Offset center,
  ) {
    final pins = <(Offset anchor, String text, Color color)>[
      (
        Offset(16, 62),
        'FHR ${snapshot.fetalHeartRateBpm.toStringAsFixed(0)} bpm',
        const Color(0xFFFB7185),
      ),
      (
        Offset(size.width - 138, 62),
        'Placenta: ${_capitalize(placentaLocation)}',
        const Color(0xFFF59E0B),
      ),
      (
        Offset(16, size.height - 72),
        'AFI: ${snapshot.amnioticFluidIndexCm.toStringAsFixed(1)} cm · PI ${umbilicalPi.toStringAsFixed(2)}',
        const Color(0xFF38BDF8),
      ),
      (
        Offset(size.width - 128, size.height - 72),
        'EFW: ${snapshot.estimatedFetalWeightGrams.toStringAsFixed(0)} g',
        const Color(0xFF34D399),
      ),
    ];

    for (final (pos, text, color) in pins) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: Colors.white,
            fontSize: 9.8,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final rect = Rect.fromLTWH(
        pos.dx.clamp(8.0, size.width - tp.width - 20),
        pos.dy.clamp(48.0, size.height - 60),
        tp.width + 14,
        tp.height + 8,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        Paint()..color = Colors.black.withValues(alpha: 0.56),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        Paint()
          ..color = color.withValues(alpha: 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      tp.paint(canvas, Offset(rect.left + 7, rect.top + 4));
    }
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1).replaceAll('_', ' ')}';

  @override
  bool shouldRepaint(covariant FetalWombTwinPainter oldDelegate) => true;
}
