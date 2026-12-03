import 'package:flutter/material.dart';

/// A full-screen loading overlay that can be used anywhere in the app.
///
/// Usage (static progress):
///   AppLoadingScreen()
///
/// Usage (driven by a Future):
///   AppLoadingScreen.fromFuture(future: myFuture, context: context)
class AppLoadingScreen extends StatefulWidget {
  /// Optional stream of progress values 0.0 → 1.0.
  /// If null, the counter animates automatically to 100%.
  final Stream<double>? progressStream;

  final Duration autoDuration;

  const AppLoadingScreen({
    super.key,
    this.progressStream,
    this.autoDuration = const Duration(milliseconds: 1800),
  });

  @override
  State<AppLoadingScreen> createState() => _AppLoadingScreenState();
}

class _AppLoadingScreenState extends State<AppLoadingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _autoProgress;
  double _streamProgress = 0.0;

  // Design colors
  static const Color _bgColor = Color(0xFF242E49);
  static const Color _crossColor = Color(0xFF2E3A5A);
  static const Color _numberColor = Color(0xFFFFFFFF);
  static const Color _percentColor = Color(0xFF2563EB);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.autoDuration,
    );

    _autoProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.progressStream == null) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Decorative cross background
          CustomPaint(painter: _CrossPatternPainter()),

          // Progress number
          Center(
            child: widget.progressStream != null
                ? StreamBuilder<double>(
                    stream: widget.progressStream,
                    builder: (context, snapshot) {
                      _streamProgress = snapshot.data ?? _streamProgress;
                      return _buildPercentText(_streamProgress * 100);
                    },
                  )
                : AnimatedBuilder(
                    animation: _autoProgress,
                    builder: (context, _) {
                      return _buildPercentText(_autoProgress.value * 100);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPercentText(double value) {
    final String number = value >= 100
        ? '100'
        : value.toStringAsFixed(1);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          number,
          style: const TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: _numberColor,
            letterSpacing: -1,
          ),
        ),
        const Text(
          '%',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: _percentColor,
          ),
        ),
      ],
    );
  }
}

/// CustomPainter that draws the large cross/plus shape
/// visible in the Figma loading screen background.
class _CrossPatternPainter extends CustomPainter {
  static const Color _crossColor = Color(0xFF2E3A5A);
  static const double _armWidth = 130.0;
  static const double _cornerRadius = 60.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _crossColor
      ..style = PaintingStyle.fill;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final halfArm = _armWidth / 2;

    // Vertical arm
    final vertPath = RRect.fromRectAndRadius(
      Rect.fromLTRB(cx - halfArm, 0, cx + halfArm, size.height),
      const Radius.circular(_cornerRadius),
    );
    canvas.drawRRect(vertPath, paint);

    // Horizontal arm
    final horzPath = RRect.fromRectAndRadius(
      Rect.fromLTRB(0, cy - halfArm, size.width, cy + halfArm),
      const Radius.circular(_cornerRadius),
    );
    canvas.drawRRect(horzPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
