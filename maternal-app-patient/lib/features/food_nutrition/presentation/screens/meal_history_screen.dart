import 'package:flutter/material.dart';
import 'package:chiguru_app_interface/features/food_nutrition/domain/models/meal_log_entry.dart';
import '../../theme/app_theme.dart';
import '../widgets/meal_log_card.dart';

class MealHistoryScreen extends StatelessWidget {
  final List<MealLogEntry> mealHistory;

  const MealHistoryScreen({super.key, required this.mealHistory});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Logged Meal History"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: mealHistory.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_toggle_off, size: 64, color: Colors.white.withOpacity(0.3)),
                  const SizedBox(height: 16),
                  Text(
                    "No meals logged yet today",
                    style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.5)),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: mealHistory.length,
              itemBuilder: (context, index) {
                return MealLogCard(entry: mealHistory[index]);
              },
            ),
    );
  }
}
