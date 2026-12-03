import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/clinical_theme.dart';
import '../models/hr_anomaly_alert.dart';

class DigitalTwinTrajectoryPanel extends StatelessWidget {
  final DigitalTwinForecast? forecast;
  final VitalsReading? latestVitals;
  final List<HrAnomalyAlert> hrAnomalies;

  const DigitalTwinTrajectoryPanel({
    super.key,
    required this.forecast,
    required this.latestVitals,
    required this.hrAnomalies,
  });

  @override
  Widget build(BuildContext context) {
    final f = forecast;
    if (f == null) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: ClinicalTheme.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ClinicalTheme.borderSubtle),
        ),
        child: const Text(
          'No Digital Twin 72-hour forecast computed for this mother yet.',
          style: TextStyle(color: ClinicalTheme.textMuted),
        ),
      );
    }

    final currentSys = latestVitals?.systolicBp ??
        (f.personalBpBaselineSystolic + f.bpDriftDelta);
    final currentDia = latestVitals?.diastolicBp ??
        (f.personalBpBaselineDiastolic + (f.bpDriftDelta * 0.5).round());

    final driftAbs = f.bpDriftDelta.abs();
    final driftColor = f.bpDriftDelta >= 25
        ? ClinicalTheme.p0Red
        : (f.bpDriftDelta >= 12 ? ClinicalTheme.p1Amber : ClinicalTheme.primaryTeal);

    final isStealthDrift = f.bpDriftDelta >= 12 && currentSys < 140;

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
                  Icon(Icons.auto_graph_rounded, color: ClinicalTheme.accentBlue, size: 19),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '72-Hour Digital Twin Trajectory & Personal Baseline Drift',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ClinicalTheme.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              _ModalityBadge(
                active: f.activeModalityCount,
                total: f.totalModalityCount,
              ),
              Text(
                'Computed ${DateFormat('MMM d, HH:mm').format(f.computedAt.toLocal())}',
                style: const TextStyle(fontSize: 11, color: ClinicalTheme.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final sideBySide = constraints.maxWidth >= 820;
              final chartCard = _TrajectoryChart(forecast: f);
              final driftCard = _BaselineDriftCard(
                forecast: f,
                currentSys: currentSys,
                currentDia: currentDia,
                driftColor: driftColor,
                driftAbs: driftAbs,
                isStealthDrift: isStealthDrift,
                hrAnomalies: hrAnomalies,
              );

              if (sideBySide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: chartCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 2, child: driftCard),
                  ],
                );
              }
              return Column(
                children: [
                  chartCard,
                  const SizedBox(height: 14),
                  driftCard,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TrajectoryChart extends StatelessWidget {
  final DigitalTwinForecast forecast;

  const _TrajectoryChart({required this.forecast});

  @override
  Widget build(BuildContext context) {
    final points = forecast.trajectoryPoints;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ClinicalTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _LegendItem(
                color: ClinicalTheme.p0Red,
                label: 'Preeclampsia 72h (${forecast.preeclampsiaRisk72h.toStringAsFixed(0)}%)',
              ),
              _LegendItem(
                color: ClinicalTheme.violetAccent,
                label: 'Preterm Labor 72h (${forecast.pretermRisk72h.toStringAsFixed(0)}%)',
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 195,
            child: points.isEmpty
                ? const Center(
                    child: Text(
                      'No trajectory points available',
                      style: TextStyle(color: ClinicalTheme.textMuted),
                    ),
                  )
                : LineChart(
                    LineChartData(
                      minX: 0,
                      maxX: 72,
                      minY: 0,
                      maxY: 100,
                      gridData: FlGridData(
                        show: true,
                        horizontalInterval: 25,
                        verticalInterval: 24,
                        getDrawingHorizontalLine: (_) => const FlLine(
                          color: ClinicalTheme.borderSubtle,
                          strokeWidth: 0.7,
                        ),
                        getDrawingVerticalLine: (_) => const FlLine(
                          color: ClinicalTheme.borderSubtle,
                          strokeWidth: 0.5,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 32,
                            interval: 25,
                            getTitlesWidget: (v, _) => Text(
                              '${v.toInt()}',
                              style: const TextStyle(
                                color: ClinicalTheme.textMuted,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 24,
                            getTitlesWidget: (v, _) => Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                v == 0 ? 'Now' : '+${v.toInt()}h',
                                style: const TextStyle(
                                  color: ClinicalTheme.textMuted,
                                  fontSize: 10,
                                ),
                              ),
                            ),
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
                            y: 80,
                            color: ClinicalTheme.p0Red.withValues(alpha: 0.45),
                            strokeWidth: 1,
                            dashArray: [5, 5],
                          ),
                          HorizontalLine(
                            y: 50,
                            color: ClinicalTheme.p1Amber.withValues(alpha: 0.35),
                            strokeWidth: 1,
                            dashArray: [4, 4],
                          ),
                        ],
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: points
                              .map((p) => FlSpot(p.hoursAhead.toDouble(), p.preeclampsiaRisk))
                              .toList(),
                          isCurved: true,
                          color: ClinicalTheme.p0Red,
                          barWidth: 2.8,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(
                            show: true,
                            color: ClinicalTheme.p0Red.withValues(alpha: 0.1),
                          ),
                        ),
                        LineChartBarData(
                          spots: points
                              .map((p) => FlSpot(p.hoursAhead.toDouble(), p.pretermRisk))
                              .toList(),
                          isCurved: true,
                          color: ClinicalTheme.violetAccent,
                          barWidth: 2.6,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(
                            show: true,
                            color: ClinicalTheme.violetAccent.withValues(alpha: 0.08),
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

class _BaselineDriftCard extends StatelessWidget {
  final DigitalTwinForecast forecast;
  final double currentSys;
  final double currentDia;
  final Color driftColor;
  final double driftAbs;
  final bool isStealthDrift;
  final List<HrAnomalyAlert> hrAnomalies;

  const _BaselineDriftCard({
    required this.forecast,
    required this.currentSys,
    required this.currentDia,
    required this.driftColor,
    required this.driftAbs,
    required this.isStealthDrift,
    required this.hrAnomalies,
  });

  @override
  Widget build(BuildContext context) {
    final sign = forecast.bpDriftDelta >= 0 ? '+' : '-';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: driftColor.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.trending_up_rounded, color: driftColor, size: 18),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Personal Baseline vs. Current Drift',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: ClinicalTheme.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: driftColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '$sign${driftAbs.toStringAsFixed(0)} mmHg',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: driftColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _BpBox(
                  label: '7-Day Rolling Baseline',
                  value:
                      '${forecast.personalBpBaselineSystolic.round()}/${forecast.personalBpBaselineDiastolic.round()}',
                  color: ClinicalTheme.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _BpBox(
                  label: 'Current Reading',
                  value: '${currentSys.round()}/${currentDia.round()}',
                  color: driftColor,
                ),
              ),
            ],
          ),
          if (isStealthDrift) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: ClinicalTheme.p1Amber.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: ClinicalTheme.p1Amber.withValues(alpha: 0.45)),
              ),
              child: Text(
                'Stealth Drift Alert: Raw BP (${currentSys.round()}/${currentDia.round()}) is <140/90, '
                'but +${driftAbs.round()} mmHg above personal baseline.',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFFFE0B2),
                ),
              ),
            ),
          ],
          if (hrAnomalies.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: ClinicalTheme.p0Red.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: ClinicalTheme.p0Red.withValues(alpha: 0.35)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.favorite_rounded, color: ClinicalTheme.p0Red, size: 15),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      hrAnomalies.first.summary,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFFFFD6D9),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (forecast.contributingFactors.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text(
              'Contributing Drivers',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: ClinicalTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            ...forecast.contributingFactors.map(
              (factor) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(color: ClinicalTheme.accentBlue)),
                    Expanded(
                      child: Text(
                        factor,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: ClinicalTheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BpBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _BpBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: ClinicalTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: ClinicalTheme.textMuted)),
          const SizedBox(height: 2),
          Text(
            '$value mmHg',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModalityBadge extends StatelessWidget {
  final int active;
  final int total;

  const _ModalityBadge({required this.active, required this.total});

  @override
  Widget build(BuildContext context) {
    final full = active >= total;
    final color = full ? ClinicalTheme.safeGreen : ClinicalTheme.p1Amber;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.sensors_rounded, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            '$active/$total sensors active',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: ClinicalTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
