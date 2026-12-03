import 'package:flutter/material.dart';

class ECGRenderer extends CustomPainter {
  final List<double> data;
  final double minVal;
  final double maxVal;

  ECGRenderer(this.data, this.minVal, this.maxVal);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;

    final paint = Paint()
      ..color = Colors.greenAccent
      ..strokeWidth = 2.5
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    final double stepX = size.width / 150; 
    
    double range = (maxVal - minVal).abs();
    if (range < 1.0) range = 1.0; 

    for (int i = 0; i < data.length; i++) {
      double x = i * stepX;
      
      // Fixed: Clamping and Padding to keep line inside box
      double normalizedY = ((data[i] - minVal) / range).clamp(0.0, 1.0);
      
      // Calculate Y with 20% padding (10% top, 10% bottom)
      double y = size.height - (normalizedY * size.height * 0.8) - (size.height * 0.1);
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    
    canvas.drawPath(path, paint..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5));
  }

  @override
  bool shouldRepaint(ECGRenderer oldDelegate) => true;
}

class FlatLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white12
      ..strokeWidth = 0.5;

    // Grid effect
    for (double i = 0; i < size.width; i += 25) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    
    // Static flat line
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      paint..color = Colors.redAccent.withOpacity(0.4)..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
