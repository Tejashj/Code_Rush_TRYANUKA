import 'package:flutter/material.dart';
import 'package:chiguru_app_interface/features/food_nutrition/domain/models/meal_log_entry.dart';
import '../../theme/app_theme.dart';
import 'package:chiguru_app_interface/features/food_nutrition/widgets/glass_card.dart';

class MealLogCard extends StatelessWidget {
  final MealLogEntry entry;

  const MealLogCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final String formattedTime =
        "${entry.timestamp.hour.toString().padLeft(2, '0')}:${entry.timestamp.minute.toString().padLeft(2, '0')}";

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: GlassCard(
        borderRadius: 14,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.cardBg,
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.borderBg),
              ),
              child: const Icon(Icons.restaurant, color: AppTheme.accentCalories, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        entry.mealName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        formattedTime,
                        style: const TextStyle(fontSize: 11, color: Colors.white54),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    entry.detectedItems.isEmpty
                        ? "Generic Food"
                        : entry.detectedItems.join(", "),
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _buildMacroPill("C", "${entry.carbs.toInt()}g", AppTheme.accentCarbs),
                      const SizedBox(width: 8),
                      _buildMacroPill("P", "${entry.protein.toInt()}g", AppTheme.accentProtein),
                      const SizedBox(width: 8),
                      _buildMacroPill("F", "${entry.fat.toInt()}g", AppTheme.accentFat),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "${entry.calories.toInt()}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.accentCalories,
                  ),
                ),
                const Text(
                  "kcal",
                  style: TextStyle(fontSize: 10, color: Colors.white54),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMacroPill(String tag, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        "$tag: $value",
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }
}
