import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/clinical_theme.dart';
import '../providers/ptt_providers.dart';

class CufflessPttTrendPanel extends ConsumerWidget {
  const CufflessPttTrendPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pttAsync = ref.watch(selectedPatientPttLogsProvider);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ClinicalTheme.borderSubtle),
      ),
      child: pttAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('Error loading PTT trend: $e'),
        data: (readings) {
          if (readings.isEmpty) {
            return const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.timeline_rounded, color: ClinicalTheme.accentBlue, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Beat-to-Beat PTT & Arterial Stiffness Chart',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ClinicalTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Text(
                  'No continuous cuffless Pulse Transit Time (PTT) telemetry recorded yet.',
                  style: TextStyle(color: ClinicalTheme.textMuted, fontSize: 13),
                ),
              ],
            );
          }

          final latest = readings.last;
          final calibrated = readings
              .where((r) => r.calibrationSource == 'oscillometric_cuff')
              .toList();
          final lastCalStr = calibrated.isNotEmpty
              ? DateFormat('MMM d, HH:mm').format(calibrated.last.recordedAt.toLocal())
              : 'Baseline Init';
          final stiffnessSpike = latest.arterialStiffnessIndex >= 1.4;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.timeline_rounded, color: ClinicalTheme.accentBlue, size: 19),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Beat-to-Beat PTT & Arterial Stiffness Chart',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: ClinicalTheme.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  _LegendPill(color: ClinicalTheme.primaryTeal, label: 'PTT (ms)'),
                  _LegendPill(color: ClinicalTheme.p0Red, label: 'Est. SBP (mmHg)'),
                  _LegendPill(color: ClinicalTheme.accentBlue, label: 'Est. DBP (mmHg)'),
                  if (stiffnessSpike)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: ClinicalTheme.p0Red.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: ClinicalTheme.p0Red.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        'STIFFNESS SPIKE (ASI ${latest.arterialStiffnessIndex.toStringAsFixed(2)})',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: ClinicalTheme.p0Red,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  _PttBadge(
                    label: 'Latest PTT',
                    value: '${latest.pttMilliseconds.round()} ms',
                    color: ClinicalTheme.primaryTeal,
                  ),
                  _PttBadge(
                    label: 'PWV',
                    value: '${latest.pulseWaveVelocityMs.toStringAsFixed(1)} m/s',
                    color: ClinicalTheme.violetAccent,
                  ),
                  _PttBadge(
                    label: 'Derived BP',
                    value:
                        '${latest.estimatedSystolicBp.round()}/${latest.estimatedDiastolicBp.round()} mmHg',
                    color: ClinicalTheme.p0Red,
                  ),
                  _PttBadge(
                    label: 'Last Cuff Calibration',
                    value: lastCalStr,
                    color: ClinicalTheme.accentBlue,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ClinicalTheme.bgElevated,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ClinicalTheme.borderSubtle),
                ),
                child: SizedBox(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      minY: 60,
                      maxY: 260,
                      gridData: FlGridData(
                        show: true,
                        horizontalInterval: 40,
                        getDrawingHorizontalLine: (_) => const FlLine(
                          color: ClinicalTheme.borderSubtle,
                          strokeWidth: 0.6,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 36,
                            interval: 40,
                            getTitlesWidget: (v, _) => Text(
                              v.toInt().toString(),
                              style: const TextStyle(
                                fontSize: 10,
                                color: ClinicalTheme.textMuted,
                              ),
                            ),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 1,
                            getTitlesWidget: (v, _) {
                              final idx = v.toInt();
                              if (idx < 0 || idx >= readings.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 5),
                                child: Text(
                                  DateFormat('HH:mm').format(readings[idx].recordedAt.toLocal()),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: ClinicalTheme.textMuted,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(
                        show: true,
                        border: Border.all(color: ClinicalTheme.borderSubtle),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: readings
                              .asMap()
                              .entries
                              .map((e) => FlSpot(e.key.toDouble(), e.value.pttMilliseconds))
                              .toList(),
                          isCurved: true,
                          color: ClinicalTheme.primaryTeal,
                          barWidth: 2.8,
                          dotData: const FlDotData(show: true),
                        ),
                        LineChartBarData(
                          spots: readings
                              .asMap()
                              .entries
                              .map((e) => FlSpot(e.key.toDouble(), e.value.estimatedSystolicBp))
                              .toList(),
                          isCurved: true,
                          color: ClinicalTheme.p0Red,
                          barWidth: 2.6,
                          dotData: const FlDotData(show: true),
                        ),
                        LineChartBarData(
                          spots: readings
                              .asMap()
                              .entries
                              .map((e) => FlSpot(e.key.toDouble(), e.value.estimatedDiastolicBp))
                              .toList(),
                          isCurved: true,
                          color: ClinicalTheme.accentBlue,
                          barWidth: 2.2,
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LegendPill extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendPill({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11, color: ClinicalTheme.textSecondary)),
      ],
    );
  }
}

class _PttBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _PttBadge({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: ClinicalTheme.textMuted)),
          Text(
            value,
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }
}
