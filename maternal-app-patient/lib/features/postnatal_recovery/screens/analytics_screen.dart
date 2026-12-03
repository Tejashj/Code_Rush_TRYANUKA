import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:chiguru_app_interface/features/postnatal_recovery/providers/providers.dart';
import 'package:chiguru_app_interface/features/postnatal_recovery/models/daily_log.dart';
import 'package:chiguru_app_interface/core/theme/app_theme.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(logsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recovery Trends'),
        backgroundColor: AppTheme.accentLight,
        centerTitle: false,
      ),
      body: logsAsync.when(
        data: (logs) {
          final now = DateTime.now();
          final todayStart = DateTime(now.year, now.month, now.day);
          final fourteenDaysAgo = todayStart.subtract(const Duration(days: 14));
          
          final filteredLogs = logs
              .where((log) => log.date.isAfter(fourteenDaysAgo) || log.date.isAtSameMomentAs(fourteenDaysAgo))
              .toList();

          // Sort chronologically (oldest first)
          filteredLogs.sort((a, b) => a.date.compareTo(b.date));

          if (filteredLogs.isEmpty) {
            return _buildEmptyState(context);
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeaderCard(context, filteredLogs),
                const SizedBox(height: 24),
                _buildChartCard(context, filteredLogs),
                const SizedBox(height: 24),
                _buildCorrelationAnalysis(context, filteredLogs),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error loading trends: $err')),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.analytics_outlined, size: 72, color: AppTheme.accent.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            'No Trend Data Yet',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Please log your daily metrics in the Track tab for a few days to view correlations between your rest and mood.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textSecondary, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context, List<DailyLog> logs) {
    double totalSleep = 0;
    double totalMood = 0;
    for (var log in logs) {
      totalSleep += log.sleepHours;
      totalMood += log.moodScore;
    }
    final avgSleep = totalSleep / logs.length;
    final avgMood = totalMood / logs.length;

    return Card(
      color: AppTheme.accentLight,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '14-Day Recovery Baselines',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.accent),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    const Text('Avg. Sleep', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(
                      '${avgSleep.toStringAsFixed(1)} hrs',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.darkSlate),
                    ),
                  ],
                ),
                Container(width: 1, height: 40, color: Colors.grey[300]),
                Column(
                  children: [
                    const Text('Avg. Mood', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(
                      '${avgMood.toStringAsFixed(1)}/10',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.darkSlate),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard(BuildContext context, List<DailyLog> logs) {
    // Generate data spots
    final List<FlSpot> moodSpots = [];
    final List<FlSpot> sleepSpots = [];

    for (int i = 0; i < logs.length; i++) {
      final log = logs[i];
      moodSpots.add(FlSpot(i.toDouble(), log.moodScore.toDouble()));
      sleepSpots.add(FlSpot(i.toDouble(), log.sleepHours));
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.only(left: 12, right: 24, top: 20, bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sleep & Mood Overlay', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildLegendItem('Mood (1-10)', AppTheme.accent),
                const SizedBox(width: 16),
                _buildLegendItem('Sleep (hours)', Colors.blueAccent),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 240,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(
                    show: true,
                    drawVerticalLine: false,
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        getTitlesWidget: (value, meta) {
                          if (value % 4 == 0) {
                            return Text(
                              value.toInt().toString(),
                              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx >= 0 && idx < logs.length) {
                            // Show date every 3 logs or on bounds to prevent crowding
                            if (idx == 0 || idx == logs.length - 1 || idx % 3 == 0) {
                              final dateStr = DateFormat('M/d').format(logs[idx].date);
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  dateStr,
                                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10),
                                ),
                              );
                            }
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border(
                      bottom: BorderSide(color: Colors.grey[300]!, width: 1),
                      left: BorderSide(color: Colors.grey[300]!, width: 1),
                    ),
                  ),
                  minX: 0,
                  maxX: (logs.length - 1).toDouble(),
                  minY: 0,
                  maxY: 16, // Covers sleep hours up to 16 and mood up to 10
                  lineBarsData: [
                    // Mood line
                    LineChartBarData(
                      spots: moodSpots,
                      isCurved: true,
                      color: AppTheme.accent,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(show: false),
                    ),
                    // Sleep line
                    LineChartBarData(
                      spots: sleepSpots,
                      isCurved: true,
                      color: Colors.blueAccent,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(show: false),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildCorrelationAnalysis(BuildContext context, List<DailyLog> logs) {
    // Basic analysis calculations
    double lowSleepMoodSum = 0;
    int lowSleepCount = 0;
    double highSleepMoodSum = 0;
    int highSleepCount = 0;

    for (var log in logs) {
      if (log.sleepHours < 6) {
        lowSleepMoodSum += log.moodScore;
        lowSleepCount++;
      } else if (log.sleepHours >= 7) {
        highSleepMoodSum += log.moodScore;
        highSleepCount++;
      }
    }

    String message = "Keep logging to reveal sleep-mood patterns.";
    if (lowSleepCount > 0 && highSleepCount > 0) {
      final avgLowSleepMood = lowSleepMoodSum / lowSleepCount;
      final avgHighSleepMood = highSleepMoodSum / highSleepCount;
      
      final difference = avgHighSleepMood - avgLowSleepMood;
      if (difference > 1.0) {
        message = "Your mood scores average ${difference.toStringAsFixed(1)} points higher on days you get 7+ hours of sleep. Prioritizing nap windows has a measurable impact on your emotional wellness.";
      } else {
        message = "Your emotional wellness remains consistent. Continue protecting your recovery hours to support cognitive stability.";
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.insights, color: AppTheme.tealAccent),
                const SizedBox(width: 8),
                Text('Recovery Insights', style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: const TextStyle(fontSize: 14, height: 1.4, color: AppTheme.darkSlate),
            ),
          ],
        ),
      ),
    );
  }
}
