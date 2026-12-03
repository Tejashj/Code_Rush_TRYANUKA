import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:chiguru_app_interface/features/aura/providers/providers.dart';
import 'package:chiguru_app_interface/features/aura/models/daily_log.dart';
import 'package:chiguru_app_interface/features/aura/models/biometric_data.dart';
import '../theme/app_theme.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(logsStreamProvider);
    final biometricsAsync = ref.watch(biometricsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recovery Analytics'),
        backgroundColor: AppTheme.spaceDark,
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Sleep to Mood Correlation
            logsAsync.when(
              data: (logs) {
                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);
                final limitDate = today.subtract(const Duration(days: 14));

                final filteredLogs = logs
                    .where((log) => log.date.isAfter(limitDate) || log.date.isAtSameMomentAs(limitDate))
                    .toList();
                
                filteredLogs.sort((a, b) => a.date.compareTo(b.date));

                if (filteredLogs.isEmpty) {
                  return _buildEmptyState(context, 'No Correlation Data Yet', 'Start tracking mood and sleep in the Track tab.');
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildBaselinesCard(context, filteredLogs),
                    const SizedBox(height: 20),
                    _buildSleepMoodChart(context, filteredLogs),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Error loading daily logs: $err'),
            ),
            const SizedBox(height: 24),

            // Wearable Biometrics Section
            const Text(
              'Wearable Biometric Trends',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textLight),
            ),
            const SizedBox(height: 12),
            biometricsAsync.when(
              data: (bios) {
                if (bios.isEmpty) {
                  return _buildEmptyState(context, 'No Biometric Telemetry', 'Wear your BLE monitor during sleep to sync heart rate and SpO2 logs.');
                }

                // Take last 20 readings for fine grain trend
                final sortedBios = bios.take(20).toList().reversed.toList();

                return Column(
                  children: [
                    _buildBiometricCard(context, sortedBios),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Error loading biometrics: $err'),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String title, String subtitle) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.bar_chart, size: 48, color: AppTheme.lavenderMuted.withValues(alpha: 0.5)),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 12, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBaselinesCard(BuildContext context, List<DailyLog> logs) {
    double totalSleep = 0;
    double totalDebt = 0;
    double totalMood = 0;
    for (var log in logs) {
      totalSleep += log.maternalSleepHours;
      totalDebt += log.sleepDebt;
      totalMood += log.moodScore;
    }
    final avgSleep = totalSleep / logs.length;
    final avgDebt = totalDebt / logs.length;
    final avgMood = totalMood / logs.length;

    return Card(
      color: AppTheme.surfaceDeep,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '14-Day Baselines',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.lavenderPrimary),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildBaseMetric('Avg Sleep', '${avgSleep.toStringAsFixed(1)}h'),
                _buildBaseMetric('Avg Debt', '${avgDebt.toStringAsFixed(1)}h'),
                _buildBaseMetric('Avg Mood', '${avgMood.toStringAsFixed(1)}/10'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBaseMetric(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textLight)),
      ],
    );
  }

  Widget _buildSleepMoodChart(BuildContext context, List<DailyLog> logs) {
    final List<FlSpot> moodSpots = [];
    final List<FlSpot> sleepSpots = [];

    for (int i = 0; i < logs.length; i++) {
      moodSpots.add(FlSpot(i.toDouble(), logs[i].moodScore.toDouble()));
      sleepSpots.add(FlSpot(i.toDouble(), logs[i].maternalSleepHours));
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.only(left: 12, right: 24, top: 20, bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sleep-to-Mood Correlations', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildLegendItem('Mood Score (1-10)', AppTheme.lavenderPrimary),
                const SizedBox(width: 16),
                _buildLegendItem('Sleep (hours)', Colors.blueAccent),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true, drawVerticalLine: false),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          if (value % 4 == 0) {
                            return Text(
                              value.toInt().toString(),
                              style: const TextStyle(color: AppTheme.textMuted, fontSize: 10),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 22,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx >= 0 && idx < logs.length) {
                            if (idx == 0 || idx == logs.length - 1 || idx % 3 == 0) {
                              final dateStr = DateFormat('M/d').format(logs[idx].date);
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  dateStr,
                                  style: const TextStyle(color: AppTheme.textMuted, fontSize: 10),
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
                    border: const Border(
                      bottom: BorderSide(color: Color(0xFF28253B), width: 1),
                      left: BorderSide(color: Color(0xFF28253B), width: 1),
                    ),
                  ),
                  minX: 0,
                  maxX: (logs.length - 1).toDouble(),
                  minY: 0,
                  maxY: 16,
                  lineBarsData: [
                    LineChartBarData(
                      spots: moodSpots,
                      isCurved: true,
                      color: AppTheme.lavenderPrimary,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(show: false),
                    ),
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
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildBiometricCard(BuildContext context, List<BiometricData> bios) {
    final List<FlSpot> hrSpots = [];
    final List<FlSpot> spo2Spots = [];

    for (int i = 0; i < bios.length; i++) {
      hrSpots.add(FlSpot(i.toDouble(), bios[i].heartRate.toDouble()));
      spo2Spots.add(FlSpot(i.toDouble(), bios[i].spo2.toDouble()));
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.only(left: 12, right: 24, top: 20, bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Autonomic Nervous System Recovery', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildLegendItem('Heart Rate (bpm)', Colors.redAccent),
                const SizedBox(width: 16),
                _buildLegendItem('SpO2 (%)', Colors.blueAccent),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 180,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true, drawVerticalLine: false),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          if (value % 20 == 0 || value == 98) {
                            return Text(
                              value.toInt().toString(),
                              style: const TextStyle(color: AppTheme.textMuted, fontSize: 10),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                    bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: const Border(
                      bottom: BorderSide(color: Color(0xFF28253B), width: 1),
                      left: BorderSide(color: Color(0xFF28253B), width: 1),
                    ),
                  ),
                  minX: 0,
                  maxX: (bios.length - 1).toDouble(),
                  minY: 40,
                  maxY: 110, // fits SpO2 around 98 and heart rate around 60-80
                  lineBarsData: [
                    LineChartBarData(
                      spots: hrSpots,
                      isCurved: true,
                      color: Colors.redAccent,
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                    ),
                    LineChartBarData(
                      spots: spo2Spots,
                      isCurved: true,
                      color: Colors.blueAccent,
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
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
}
