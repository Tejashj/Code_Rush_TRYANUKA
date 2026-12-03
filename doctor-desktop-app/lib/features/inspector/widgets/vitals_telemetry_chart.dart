import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/clinical_theme.dart';

class VitalsTelemetryChart extends StatelessWidget {
  final List<VitalsReading> readings;

  const VitalsTelemetryChart({super.key, required this.readings});

  @override
  Widget build(BuildContext context) {
    if (readings.isEmpty) {
      return _emptyCard('No ESP32 or clinical vitals readings recorded yet.');
    }

    final latest = readings.last;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ClinicalTheme.borderSubtle),
      ),
      child: Column(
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
                  Icon(Icons.monitor_heart_rounded, color: ClinicalTheme.accentBlue, size: 18),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Vitals Telemetry History (BP, Heart Rate & SpO₂)',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ClinicalTheme.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const _LegendDot(color: ClinicalTheme.p0Red, label: 'Systolic BP'),
              const _LegendDot(color: ClinicalTheme.accentBlue, label: 'Diastolic BP'),
              const _LegendDot(color: ClinicalTheme.primaryTeal, label: 'SpO₂ %'),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              _MetricBadge('Latest BP', '${latest.systolicBp.round()}/${latest.diastolicBp.round()} mmHg', ClinicalTheme.p0Red),
              _MetricBadge('Heart Rate', '${latest.heartRate.round()} bpm', ClinicalTheme.p1Amber),
              _MetricBadge('SpO₂', '${latest.spO2.toStringAsFixed(1)}%', ClinicalTheme.primaryTeal),
              _MetricBadge('Hemoglobin', '${latest.hemoglobin.toStringAsFixed(1)} g/dL', ClinicalTheme.violetAccent),
              _MetricBadge('Fetal HR', '${latest.fetalHeartRate.round()} bpm', ClinicalTheme.accentBlue),
              _MetricBadge('Urine Protein', '+${latest.urineProtein.round()}', ClinicalTheme.p2Yellow),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 210,
            child: LineChart(
              LineChartData(
                minY: 50,
                maxY: 190,
                gridData: FlGridData(
                  show: true,
                  horizontalInterval: 20,
                  getDrawingHorizontalLine: (_) => const FlLine(
                    color: ClinicalTheme.borderSubtle,
                    strokeWidth: 0.7,
                  ),
                ),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      interval: 30,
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
                        if (idx < 0 || idx >= readings.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            DateFormat('HH:mm').format(readings[idx].recordedAt.toLocal()),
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
                      y: 140,
                      color: ClinicalTheme.p0Red.withValues(alpha: 0.4),
                      strokeWidth: 1,
                      dashArray: [5, 5],
                      label: HorizontalLineLabel(
                        show: true,
                        alignment: Alignment.topRight,
                        style: const TextStyle(
                          color: ClinicalTheme.p0Red,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                        labelResolver: (_) => 'HTN 140',
                      ),
                    ),
                  ],
                ),
                lineBarsData: [
                  _line(
                    readings.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.systolicBp)).toList(),
                    ClinicalTheme.p0Red,
                  ),
                  _line(
                    readings.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.diastolicBp)).toList(),
                    ClinicalTheme.accentBlue,
                  ),
                  _line(
                    readings.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.spO2)).toList(),
                    ClinicalTheme.primaryTeal,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  LineChartBarData _line(List<FlSpot> spots, Color color) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      color: color,
      barWidth: 2.6,
      dotData: const FlDotData(show: true),
      belowBarData: BarAreaData(
        show: true,
        color: color.withValues(alpha: 0.08),
      ),
    );
  }

  Widget _emptyCard(String msg) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ClinicalTheme.borderSubtle),
      ),
      child: Text(msg, style: const TextStyle(color: ClinicalTheme.textMuted)),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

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
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: ClinicalTheme.textSecondary),
        ),
      ],
    );
  }
}

class _MetricBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetricBadge(this.label, this.value, this.color);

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
