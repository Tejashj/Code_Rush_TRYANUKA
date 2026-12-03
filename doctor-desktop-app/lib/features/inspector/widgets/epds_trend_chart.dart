import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/clinical_theme.dart';

class EpdsTrendChart extends StatelessWidget {
  final List<EpdsRecord> records;

  const EpdsTrendChart({super.key, required this.records});

  @override
  Widget build(BuildContext context) {
    final latest = records.isNotEmpty ? records.last : null;
    final hasEmergencyLock = latest?.isEmergencyLocked ?? false;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasEmergencyLock
              ? ClinicalTheme.p0Red.withValues(alpha: 0.6)
              : ClinicalTheme.borderSubtle,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology_rounded, color: ClinicalTheme.violetAccent, size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'EPDS Postnatal Mental Health Trend',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: ClinicalTheme.textPrimary,
                  ),
                ),
              ),
              if (latest != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (hasEmergencyLock
                            ? ClinicalTheme.p0Red
                            : ClinicalTheme.violetAccent)
                        .withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Score ${latest.totalScore}/30',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: hasEmergencyLock
                          ? ClinicalTheme.p0Red
                          : ClinicalTheme.violetAccent,
                    ),
                  ),
                ),
            ],
          ),
          if (hasEmergencyLock) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: ClinicalTheme.p0Red.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: ClinicalTheme.p0Red.withValues(alpha: 0.5)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.lock_rounded, color: ClinicalTheme.p0Red, size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'EMERGENCY LOCK ACTIVE (Score >= 13 or Q10 Self-Harm > 0). Immediate psychiatric/ASHA outreach required.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFFFD6D9),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (records.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'No EPDS assessments synced yet.',
                  style: TextStyle(color: ClinicalTheme.textMuted),
                ),
              ),
            )
          else
            SizedBox(
              height: 165,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: 30,
                  gridData: FlGridData(
                    show: true,
                    horizontalInterval: 5,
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
                        reservedSize: 28,
                        interval: 10,
                        getTitlesWidget: (v, _) => Text(
                          v.toInt().toString(),
                          style: const TextStyle(color: ClinicalTheme.textMuted, fontSize: 10),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        getTitlesWidget: (value, _) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= records.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              DateFormat('MMM d').format(records[idx].recordedAt.toLocal()),
                              style: const TextStyle(
                                color: ClinicalTheme.textMuted,
                                fontSize: 10,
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
                  extraLinesData: ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(
                        y: 13,
                        color: ClinicalTheme.p0Red.withValues(alpha: 0.55),
                        strokeWidth: 1,
                        dashArray: [4, 4],
                        label: HorizontalLineLabel(
                          show: true,
                          alignment: Alignment.topRight,
                          style: const TextStyle(
                            color: ClinicalTheme.p0Red,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                          labelResolver: (_) => 'Threshold 13',
                        ),
                      ),
                    ],
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: records
                          .asMap()
                          .entries
                          .map((e) => FlSpot(e.key.toDouble(), e.value.totalScore.toDouble()))
                          .toList(),
                      isCurved: true,
                      color: ClinicalTheme.violetAccent,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: ClinicalTheme.violetAccent.withValues(alpha: 0.14),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
