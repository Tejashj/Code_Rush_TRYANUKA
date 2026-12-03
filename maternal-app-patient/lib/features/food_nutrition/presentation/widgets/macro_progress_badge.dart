import 'package:flutter/material.dart';
import 'package:chiguru_app_interface/features/food_nutrition/widgets/glass_card.dart';

class MacroProgressBadge extends StatelessWidget {
  final String label;
  final double amount;
  final double target;
  final Color color;

  const MacroProgressBadge({
    super.key,
    required this.label,
    required this.amount,
    required this.target,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final double pct = target > 0 ? (amount / target).clamp(0.0, 1.0) : 0.0;

    return GlassCard(
      borderRadius: 16,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
      child: Column(
        children: [
          SizedBox(
            width: 50,
            height: 50,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: pct,
                  strokeWidth: 5,
                  backgroundColor: Colors.white.withOpacity(0.08),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
                Text(
                  "${(pct * 100).toInt()}%",
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white60,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "${amount.toInt()}g",
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
