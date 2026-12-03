import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class HydrationColorPicker extends StatefulWidget {
  final ValueChanged<Color> onColorSelected;
  final Color? initialColor;

  const HydrationColorPicker({
    super.key,
    required this.onColorSelected,
    this.initialColor,
  });

  @override
  State<HydrationColorPicker> createState() => _HydrationColorPickerState();
}

class _HydrationColorPickerState extends State<HydrationColorPicker> {
  final List<Color> _hydrationColors = [
    const Color(0xFFFFFDD0),
    const Color(0xFFFFFFA1),
    const Color(0xFFFFE135),
    const Color(0xFFFFC30B),
    const Color(0xFFFF8C00),
    const Color(0xFFC04000),
  ];

  late Color _selectedColor;

  @override
  void initState() {
    super.initState();
    _selectedColor = widget.initialColor ?? _hydrationColors.first;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Hydration Hue (Urine Color)',
          style: TextStyle(
            fontSize: 18, 
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _hydrationColors.length,
            itemBuilder: (context, index) {
              final color = _hydrationColors[index];
              final isSelected = color == _selectedColor;
              
              Widget drop = GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedColor = color;
                  });
                  widget.onColorSelected(color);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: CustomPaint(
                    size: const Size(45, 60),
                    painter: WaterDropPainter(
                      color: color, 
                      isSelected: isSelected,
                    ),
                  ),
                ),
              );

              if (isSelected) {
                drop = drop.animate(key: ValueKey(color))
                  .scaleXY(begin: 1.0, end: 1.2, duration: 300.ms, curve: Curves.easeOutBack)
                  .moveY(begin: 0, end: -10, duration: 300.ms, curve: Curves.easeOutBack);
              }

              return drop;
            },
          ),
        ),
      ],
    );
  }
}

class WaterDropPainter extends CustomPainter {
  final Color color;
  final bool isSelected;

  WaterDropPainter({required this.color, required this.isSelected});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    if (isSelected) {
      // Glow is handled separately below
    }

    final path = Path();
    path.moveTo(size.width / 2, 0); // Top point
    path.quadraticBezierTo(
      size.width, size.height * 0.7, 
      size.width / 2, size.height
    );
    path.quadraticBezierTo(
      0, size.height * 0.7, 
      size.width / 2, 0
    );

    // Draw the glow if selected
    if (isSelected) {
      final glowPaint = Paint()
        ..color = color.withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawPath(path, glowPaint);
    }

    canvas.drawPath(path, paint);
    
    // Add a small highlight reflection
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;
      
    canvas.drawCircle(Offset(size.width * 0.35, size.height * 0.7), size.width * 0.1, highlightPaint);
  }

  @override
  bool shouldRepaint(covariant WaterDropPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.isSelected != isSelected;
  }
}
