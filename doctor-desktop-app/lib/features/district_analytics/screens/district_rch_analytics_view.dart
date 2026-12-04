import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/clinical_theme.dart';
import '../providers/district_analytics_providers.dart';

class DistrictRchAnalyticsView extends ConsumerWidget {
  const DistrictRchAnalyticsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = ref.watch(districtRchMetricsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'District RCH / NHM Maternal Audit Analytics',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: ClinicalTheme.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Real-time epidemiological risk stratification & SLA performance across Chiguru PHCs',
                    style: TextStyle(fontSize: 12.5, color: ClinicalTheme.textSecondary),
                  ),
                ],
              ),
              FilledButton.icon(
                onPressed: () => _openCsvExportDialog(context, metrics),
                icon: const Icon(Icons.download_rounded, size: 17),
                label: const Text('Export NHM Monthly Line-List CSV'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // SLA Scorecard Row
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _SlaCard(
                title: 'Avg P0 SOS Ack Latency',
                value: '${metrics.avgP0AckLatencyMin.toStringAsFixed(1)} min',
                subtitle: 'Target SLA: < 5.0 min',
                color: ClinicalTheme.primaryTeal,
                icon: Icons.timer_rounded,
              ),
              _SlaCard(
                title: 'ASHA Visit Order Ack Rate',
                value: '${metrics.ashaVisitCompletionPct.round()}%',
                subtitle: 'Household follow-up compliance',
                color: ClinicalTheme.accentBlue,
                icon: Icons.directions_walk_rounded,
              ),
              _SlaCard(
                title: 'MedMesh Offline Sync Recovery',
                value: '${metrics.medmeshSyncRecoveryPct.round()}%',
                subtitle: 'BLE / Offline Replay packets recovered',
                color: ClinicalTheme.violetAccent,
                icon: Icons.hub_rounded,
              ),
              _SlaCard(
                title: 'High-Risk Mothers (P0 / P1)',
                value: '${metrics.p0Count + metrics.p1Count} / ${metrics.totalCohort}',
                subtitle: '${metrics.p0Count} P0 Critical • ${metrics.p1Count} P1 High',
                color: ClinicalTheme.p0Red,
                icon: Icons.warning_amber_rounded,
              ),
            ],
          ),
          const SizedBox(height: 20),
          // High-Risk Stratification Chart + PHC Breakdown Table
          LayoutBuilder(
            builder: (context, constraints) {
              final sideBySide = constraints.maxWidth >= 920;
              final chartCard = _StratificationBarCard(metrics: metrics);
              final tableCard = _PhcBreakdownCard(metrics: metrics);

              if (sideBySide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: chartCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: tableCard),
                  ],
                );
              }
              return Column(
                children: [
                  chartCard,
                  const SizedBox(height: 16),
                  tableCard,
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _openCsvExportDialog(
    BuildContext context,
    DistrictRchMetrics metrics,
  ) async {
    final csv = buildNhmLineListCsv(metrics);
    final savedPath = await saveNhmCsvReport(csv);
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('NHM Monthly High-Risk Line-List (CSV)'),
        content: SizedBox(
          width: 660,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                savedPath != null
                    ? 'Saved to: $savedPath'
                    : 'Preview ready (copy to clipboard below).',
                style: const TextStyle(
                  fontSize: 12,
                  color: ClinicalTheme.primaryTeal,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ClinicalTheme.bgElevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: ClinicalTheme.borderSubtle),
                ),
                child: SelectableText(
                  csv,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: csv));
              if (ctx.mounted) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('NHM CSV copied to clipboard.')),
                );
              }
            },
            child: const Text('Copy CSV'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _SlaCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final IconData icon;

  const _SlaCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 265,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: ClinicalTheme.textSecondary,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: ClinicalTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StratificationBarCard extends StatelessWidget {
  final DistrictRchMetrics metrics;

  const _StratificationBarCard({required this.metrics});

  @override
  Widget build(BuildContext context) {
    final bars = [
      ('Preeclampsia\nDrift', metrics.preeclampsiaDriftCount.toDouble(), ClinicalTheme.p0Red),
      ('Severe Anemia\n(Hb < 7.0)', metrics.severeAnemiaCount.toDouble(), ClinicalTheme.p1Amber),
      ('GDM\n(DIPSI > 120)', metrics.gdmDipsiCount.toDouble(), ClinicalTheme.accentBlue),
      ('Postpartum\nPPH Risk', metrics.postpartumPphCount.toDouble(), ClinicalTheme.violetAccent),
    ];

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
          const Text(
            'High-Risk Cohort Stratification Across Chiguru',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: ClinicalTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 6,
                gridData: FlGridData(
                  show: true,
                  horizontalInterval: 1,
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
                      interval: 1,
                      getTitlesWidget: (v, _) => Text(
                        v.toInt().toString(),
                        style: const TextStyle(fontSize: 10, color: ClinicalTheme.textMuted),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      getTitlesWidget: (v, _) {
                        final idx = v.toInt();
                        if (idx < 0 || idx >= bars.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            bars[idx].$1,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: ClinicalTheme.textSecondary,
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
                barGroups: bars.asMap().entries.map((e) {
                  return BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: e.value.$2,
                        color: e.value.$3,
                        width: 28,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhcBreakdownCard extends StatelessWidget {
  final DistrictRchMetrics metrics;

  const _PhcBreakdownCard({required this.metrics});

  @override
  Widget build(BuildContext context) {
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
          const Text(
            'Chiguru PHC Cohort & ASHA Activity Breakdown',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: ClinicalTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 20,
              columns: const [
                DataColumn(label: Text('PHC / CHC')),
                DataColumn(label: Text('MOTHERS')),
                DataColumn(label: Text('P0/P1 RISK')),
                DataColumn(label: Text('ASHA VISITS')),
              ],
              rows: metrics.phcBreakdown.map((p) {
                return DataRow(
                  cells: [
                    DataCell(
                      Text(p.phcName, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    DataCell(Text('${p.totalMothers}')),
                    DataCell(
                      Text(
                        '${p.highRiskCount}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: p.highRiskCount > 0
                              ? ClinicalTheme.p0Red
                              : ClinicalTheme.safeGreen,
                        ),
                      ),
                    ),
                    DataCell(Text('${p.ashaVisitsCount}')),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
