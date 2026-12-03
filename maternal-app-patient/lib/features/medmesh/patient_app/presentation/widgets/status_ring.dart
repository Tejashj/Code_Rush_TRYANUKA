import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Animated status ring showing BLE mesh activity and peer count.
class StatusRing extends StatelessWidget {
  final bool isActive;
  final int peerCount;

  const StatusRing({
    super.key,
    required this.isActive,
    required this.peerCount,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? const Color(0xFF2ED573) : const Color(0xFFFF4757);
    return SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer pulsing ring
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color.withOpacity(0.3), width: 2),
            ),
          )
              .animate(onPlay: (ctrl) => ctrl.repeat())
              .scale(
                begin: const Offset(0.95, 0.95),
                end: const Offset(1.05, 1.05),
                duration: 1200.ms,
                curve: Curves.easeInOut,
              )
              .fade(
                begin: 0.3,
                end: 0.8,
                duration: 1200.ms,
              ),
          // Inner filled circle
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.15),
              border: Border.all(color: color, width: 2),
            ),
            child: Center(
              child: Text(
                '$peerCount',
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
