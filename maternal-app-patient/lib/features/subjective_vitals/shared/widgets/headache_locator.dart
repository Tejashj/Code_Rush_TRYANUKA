import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/core/database/schemas.dart';

class HeadacheLocator extends StatefulWidget {
  final ValueChanged<HeadacheLocation> onLocationSelected;

  const HeadacheLocator({super.key, required this.onLocationSelected});

  @override
  State<HeadacheLocator> createState() => _HeadacheLocatorState();
}

class _HeadacheLocatorState extends State<HeadacheLocator> {
  HeadacheLocation _selectedLocation = HeadacheLocation.none;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          'Pinpoint Headache Location',
          style: TextStyle(
            fontSize: 18, 
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 24),
        GestureDetector(
          onTapUp: (details) {
            final localOffset = details.localPosition;
            
            // Assume the widget is 160x220
            if (localOffset.dy < 90 && localOffset.dx > 60) {
              _updateLocation(HeadacheLocation.forehead);
            } else if (localOffset.dy > 130 && localOffset.dx < 100) {
              _updateLocation(HeadacheLocation.baseOfNeck);
            } else {
              _updateLocation(HeadacheLocation.none);
            }
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(160, 220),
                painter: ModernHeadSilhouettePainter(),
              ),
              // Forehead Glow
              if (_selectedLocation == HeadacheLocation.forehead)
                Positioned(
                  top: 30,
                  right: 35,
                  child: _buildGlow(),
                ),
              // Base of Neck Glow
              if (_selectedLocation == HeadacheLocation.baseOfNeck)
                Positioned(
                  bottom: 30,
                  left: 35,
                  child: _buildGlow(),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Selected: ${_getLabelForLocation(_selectedLocation)}',
          style: TextStyle(
            fontSize: 15,
            color: const Color(0xFF00FFCC),
            fontWeight: FontWeight.w600,
            letterSpacing: 1.1,
          ),
        ).animate(key: ValueKey(_selectedLocation)).fadeIn(duration: 300.ms).slideY(begin: 0.2, end: 0),
      ],
    );
  }

  Widget _buildGlow() {
    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFFF007F),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF007F).withValues(alpha: 0.8),
            blurRadius: 30,
            spreadRadius: 10,
          )
        ],
      ),
    ).animate(onPlay: (controller) => controller.repeat(reverse: true))
     .scaleXY(begin: 1.0, end: 1.3, duration: 1.seconds)
     .fade(begin: 0.7, end: 1.0, duration: 1.seconds);
  }

  void _updateLocation(HeadacheLocation location) {
    setState(() {
      _selectedLocation = location;
    });
    widget.onLocationSelected(location);
  }

  String _getLabelForLocation(HeadacheLocation loc) {
    switch (loc) {
      case HeadacheLocation.forehead:
        return 'Forehead / Frontal Lobe';
      case HeadacheLocation.baseOfNeck:
        return 'Base of Neck';
      case HeadacheLocation.none:
        return 'None';
    }
  }
}

class ModernHeadSilhouettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2A2D43)
      ..style = PaintingStyle.fill
      ..strokeWidth = 2.0;
      
    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Draw a more refined side profile silhouette
    final path = Path();
    path.moveTo(size.width * 0.5, size.height * 0.1);
    
    // Top of head to forehead
    path.quadraticBezierTo(size.width * 0.9, size.height * 0.1, size.width * 0.95, size.height * 0.3);
    
    // Forehead to nose bridge
    path.quadraticBezierTo(size.width * 0.95, size.height * 0.45, size.width * 0.85, size.height * 0.5);
    
    // Nose to chin
    path.quadraticBezierTo(size.width * 0.9, size.height * 0.7, size.width * 0.75, size.height * 0.75);
    
    // Chin to neck
    path.quadraticBezierTo(size.width * 0.6, size.height * 0.8, size.width * 0.55, size.height * 0.95);
    
    // Neck base
    path.lineTo(size.width * 0.25, size.height * 0.95);
    
    // Back of neck up to occipital
    path.quadraticBezierTo(size.width * 0.3, size.height * 0.6, size.width * 0.2, size.height * 0.4);
    
    // Occipital back to top
    path.quadraticBezierTo(size.width * 0.2, size.height * 0.1, size.width * 0.5, size.height * 0.1);

    canvas.drawPath(path, paint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
