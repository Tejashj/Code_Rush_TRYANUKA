import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/core/database/schemas.dart';

class EdemaTracker extends StatefulWidget {
  final ValueChanged<PittingDepth> onEdemaUpdated;

  const EdemaTracker({super.key, required this.onEdemaUpdated});

  @override
  State<EdemaTracker> createState() => _EdemaTrackerState();
}

class _EdemaTrackerState extends State<EdemaTracker> {
  PittingDepth _selectedDepth = PittingDepth.none;

  void _setDepth(PittingDepth depth) {
    setState(() {
      _selectedDepth = depth;
    });
    widget.onEdemaUpdated(depth);
  }

  String _getDepthLabel(PittingDepth depth) {
    switch (depth) {
      case PittingDepth.none:
        return 'None (Normal)';
      case PittingDepth.mild2mm:
        return 'Mild (2mm Pitting)';
      case PittingDepth.moderate4mm:
        return 'Moderate (4mm Pitting)';
      case PittingDepth.severe8mm:
        return 'Severe (8mm+ Pitting)';
    }
  }

  Color _getDepthColor(PittingDepth depth) {
    switch (depth) {
      case PittingDepth.none:
        return const Color(0xFF00FFCC);
      case PittingDepth.mild2mm:
        return const Color(0xFFFFC30B);
      case PittingDepth.moderate4mm:
        return const Color(0xFFFF8C00);
      case PittingDepth.severe8mm:
        return const Color(0xFFFF007F);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Pitting Edema (Swelling) Tracker',
          style: TextStyle(
            fontSize: 18, 
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.1,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        const Text(
          'Press on your shin/ankle. How deep does the indentation stay?',
          style: TextStyle(color: Colors.white70, fontSize: 13),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        
        // Foot Graphic
        Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(120, 160),
                painter: FootGraphicPainter(
                  glowColor: _getDepthColor(_selectedDepth),
                  isSwollen: _selectedDepth != PittingDepth.none,
                ),
              ),
              if (_selectedDepth != PittingDepth.none)
                Positioned(
                  right: 25,
                  bottom: 50,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _getDepthColor(_selectedDepth),
                      boxShadow: [
                        BoxShadow(
                          color: _getDepthColor(_selectedDepth).withValues(alpha: 0.8),
                          blurRadius: 15,
                          spreadRadius: 5,
                        )
                      ],
                    ),
                  ).animate(key: ValueKey(_selectedDepth)).scale(begin: const Offset(0.5, 0.5), end: const Offset(1.0, 1.0), curve: Curves.elasticOut, duration: 600.ms),
                ),
            ],
          ),
        ),
        
        const SizedBox(height: 32),
        
        // Segmented Control
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: PittingDepth.values.map((depth) {
            final isSelected = _selectedDepth == depth;
            final color = _getDepthColor(depth);
            
            return GestureDetector(
              onTap: () => _setDepth(depth),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? color.withValues(alpha: 0.2) : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? color : Colors.white.withValues(alpha: 0.2),
                    width: 2,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.3),
                            blurRadius: 10,
                            spreadRadius: 1,
                          )
                        ]
                      : [],
                ),
                child: Text(
                  _getDepthLabel(depth).split(' ').first,
                  style: TextStyle(
                    color: isSelected ? color : Colors.white,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        
        const SizedBox(height: 16),
        
        // Full Readout
        AnimatedSwitcher(
          duration: 300.ms,
          child: Text(
            _getDepthLabel(_selectedDepth),
            key: ValueKey(_selectedDepth),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: _getDepthColor(_selectedDepth),
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class FootGraphicPainter extends CustomPainter {
  final Color glowColor;
  final bool isSwollen;

  FootGraphicPainter({required this.glowColor, required this.isSwollen});

  @override
  void paint(Canvas canvas, Size size) {
    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final fillPaint = Paint()
      ..color = const Color(0xFF2A2D43)
      ..style = PaintingStyle.fill;

    // Stylized Foot & Ankle
    final path = Path();
    path.moveTo(size.width * 0.4, 0); // Top left calf
    path.lineTo(size.width * 0.6, 0); // Top right calf
    
    // Right side down to ankle
    path.quadraticBezierTo(size.width * 0.7, size.height * 0.5, size.width * 0.6, size.height * 0.7);
    
    // Swollen curve (if applicable)
    if (isSwollen) {
      path.quadraticBezierTo(size.width * 0.8, size.height * 0.8, size.width * 0.9, size.height * 0.9);
    } else {
      path.quadraticBezierTo(size.width * 0.7, size.height * 0.8, size.width * 0.9, size.height * 0.95);
    }
    
    // Toes
    path.lineTo(size.width * 0.9, size.height * 1.0);
    path.lineTo(size.width * 0.1, size.height * 1.0); // Heel
    
    // Heel to Achilles
    path.quadraticBezierTo(size.width * 0.2, size.height * 0.8, size.width * 0.35, size.height * 0.7);
    
    // Achilles to calf
    path.quadraticBezierTo(size.width * 0.3, size.height * 0.4, size.width * 0.4, 0);

    // If swollen, draw a glowing aura behind the path
    if (isSwollen) {
      final auraPaint = Paint()
        ..color = glowColor.withValues(alpha: 0.3)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
      canvas.drawPath(path, auraPaint);
    }

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant FootGraphicPainter oldDelegate) {
    return oldDelegate.glowColor != glowColor || oldDelegate.isSwollen != isSwollen;
  }
}
