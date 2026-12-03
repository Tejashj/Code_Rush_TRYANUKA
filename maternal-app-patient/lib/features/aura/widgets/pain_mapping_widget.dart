import 'dart:convert';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PainPoint {
  final double x; // normalized 0.0 to 1.0
  final double y; // normalized 0.0 to 1.0
  final String region;
  final int intensity;

  PainPoint({
    required this.x,
    required this.y,
    required this.region,
    required this.intensity,
  });

  Map<String, dynamic> toJson() => {
        'x': x,
        'y': y,
        'region': region,
        'intensity': intensity,
      };

  factory PainPoint.fromJson(Map<String, dynamic> json) => PainPoint(
        x: (json['x'] as num).toDouble(),
        y: (json['y'] as num).toDouble(),
        region: json['region'] as String,
        intensity: json['intensity'] as int,
      );
}

class PainMappingWidget extends StatefulWidget {
  final String initialPainPointsJson;
  final ValueChanged<String> onChanged;

  const PainMappingWidget({
    super.key,
    required this.initialPainPointsJson,
    required this.onChanged,
  });

  @override
  State<PainMappingWidget> createState() => _PainMappingWidgetState();
}

class _PainMappingWidgetState extends State<PainMappingWidget> {
  List<PainPoint> _painPoints = [];
  int _selectedIntensity = 5;

  @override
  void initState() {
    super.initState();
    _loadInitialPoints();
  }

  void _loadInitialPoints() {
    try {
      if (widget.initialPainPointsJson.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(widget.initialPainPointsJson);
        setState(() {
          _painPoints = decoded.map((e) => PainPoint.fromJson(e)).toList();
        });
      }
    } catch (e) {
      _painPoints = [];
    }
  }

  void _handleTap(TapUpDetails details, Size size) {
    final double normalizedX = details.localPosition.dx / size.width;
    final double normalizedY = details.localPosition.dy / size.height;

    // Resolve region based on vertical coordinate
    String region = 'Abdomen (C-Section)';
    if (normalizedY > 0.65) {
      region = 'Pelvic Floor / Strain';
    } else if (normalizedX < 0.3 || normalizedX > 0.7) {
      region = 'Lower Back / Flank';
    }

    setState(() {
      // Add or replace point in proximity
      _painPoints.removeWhere((p) => (p.x - normalizedX).abs() < 0.08 && (p.y - normalizedY).abs() < 0.08);
      
      _painPoints.add(
        PainPoint(
          x: normalizedX,
          y: normalizedY,
          region: region,
          intensity: _selectedIntensity,
        ),
      );
    });
    _triggerCallback();
  }

  void _clearPoints() {
    setState(() {
      _painPoints.clear();
    });
    _triggerCallback();
  }

  void _triggerCallback() {
    final serialized = jsonEncode(_painPoints.map((e) => e.toJson()).toList());
    widget.onChanged(serialized);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Torso Pain Mapping',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                TextButton.icon(
                  onPressed: _clearPoints,
                  icon: const Icon(Icons.clear_all, size: 16, color: AppTheme.coralAlert),
                  label: const Text('Clear', style: TextStyle(color: AppTheme.coralAlert, fontSize: 12)),
                ),
              ],
            ),
            const Text(
              'Tap where you feel strain or discomfort to map pain points:',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 16),

            // Paint canvas area
            Center(
              child: GestureDetector(
                onTapUp: (details) {
                  // Canvas size constant for simplicity
                  const size = Size(220, 240);
                  _handleTap(details, size);
                },
                child: Container(
                  width: 220,
                  height: 240,
                  decoration: BoxDecoration(
                    color: AppTheme.spaceDark.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF28253B)),
                  ),
                  child: CustomPaint(
                    painter: TorsoPainPainter(_painPoints),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Controls
            Row(
              children: [
                const Text('Set Intensity: ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                Expanded(
                  child: Slider(
                    value: _selectedIntensity.toDouble(),
                    min: 1,
                    max: 10,
                    divisions: 9,
                    label: '$_selectedIntensity',
                    onChanged: (val) {
                      setState(() {
                        _selectedIntensity = val.toInt();
                      });
                    },
                  ),
                ),
                Text('$_selectedIntensity/10', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.lavenderPrimary)),
              ],
            ),
            if (_painPoints.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Last mapped: ${_painPoints.last.region} (Intensity: ${_painPoints.last.intensity}/10)',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: AppTheme.sageGreen, fontWeight: FontWeight.w600),
              ),
            ]
          ],
        ),
      ),
    );
  }
}

class TorsoPainPainter extends CustomPainter {
  final List<PainPoint> painPoints;

  TorsoPainPainter(this.painPoints);

  @override
  void paint(Canvas canvas, Size size) {
    final paintBody = Paint()
      ..color = AppTheme.lavenderMuted.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;

    final paintOutline = Paint()
      ..color = AppTheme.lavenderMuted.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Draw silhouette of lower torso / pelvic region
    final path = Path()
      ..moveTo(size.width * 0.25, size.height * 0.1) // Waist left
      ..lineTo(size.width * 0.75, size.height * 0.1) // Waist right
      ..quadraticBezierTo(size.width * 0.8, size.height * 0.4, size.width * 0.85, size.height * 0.7) // Hip right
      ..quadraticBezierTo(size.width * 0.75, size.height * 0.9, size.width * 0.5, size.height * 0.95) // Pelvic bottom right
      ..quadraticBezierTo(size.width * 0.25, size.height * 0.9, size.width * 0.15, size.height * 0.7) // Pelvic bottom left
      ..quadraticBezierTo(size.width * 0.2, size.height * 0.4, size.width * 0.25, size.height * 0.1) // Hip left
      ..close();

    canvas.drawPath(path, paintBody);
    canvas.drawPath(path, paintOutline);

    // Draw C-Section Scar Line (Lower Abdomen guide)
    final paintScarGuide = Paint()
      ..color = AppTheme.coralAlert.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.35, size.height * 0.55),
      Offset(size.width * 0.65, size.height * 0.55),
      paintScarGuide,
    );

    // Paint active pain hotspots
    for (var point in painPoints) {
      final center = Offset(point.x * size.width, point.y * size.height);
      final double radius = 8.0 + (point.intensity * 1.5);
      
      // Outer glow
      final paintGlow = Paint()
        ..color = AppTheme.coralAlert.withValues(alpha: 0.3)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(center, radius + 4, paintGlow);

      // Inner Core
      final paintCore = Paint()
        ..color = AppTheme.coralAlert
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center, 5.0, paintCore);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
