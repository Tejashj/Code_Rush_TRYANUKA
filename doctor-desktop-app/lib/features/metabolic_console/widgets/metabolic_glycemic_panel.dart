import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/clinical_theme.dart';
import '../../inspector/providers/inspector_providers.dart';
import '../providers/metabolic_providers.dart';

class MetabolicGlycemicPanel extends ConsumerWidget {
  final PatientClinicalBundle bundle;

  const MetabolicGlycemicPanel({super.key, required this.bundle});

  Color _tierColor(GdmRiskTier tier) => switch (tier) {
        GdmRiskTier.gdmInsulinReview => ClinicalTheme.p0Red,
        GdmRiskTier.borderlineDietControl => ClinicalTheme.p1Amber,
        GdmRiskTier.normal => ClinicalTheme.safeGreen,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(selectedPatientMetabolicProvider);
    final prescribedIds = ref.watch(prescribedMetabolicIdsProvider);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ClinicalTheme.borderSubtle),
      ),
      child: logsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('Error loading metabolic console: $e'),
        data: (logs) {
          if (logs.isEmpty) {
            return const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.grain_rounded, color: ClinicalTheme.p1Amber, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Gestational Diabetes (GDM) & Thyroid Metabolic Console',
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
                  'No DIPSI/IADPSG glycemic or TSH metabolic logs recorded yet.',
                  style: TextStyle(color: ClinicalTheme.textMuted, fontSize: 13),
                ),
              ],
            );
          }

          final latest = logs.last;
          final color = _tierColor(latest.gdmRiskTier);
          final isPrescribed = prescribedIds.contains(latest.id);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.monitor_weight_outlined, color: color, size: 19),
                      const SizedBox(width: 8),
                      const Flexible(
                        child: Text(
                          'Gestational Diabetes (GDM) & Thyroid Metabolic Console',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: ClinicalTheme.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: color.withValues(alpha: 0.45)),
                        ),
                        child: Text(
                          latest.gdmRiskTier.displayLabel,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  FilledButton.icon(
                    onPressed: isPrescribed
                        ? null
                        : () async {
                            await ref
                                .read(metabolicProtocolDispatcherProvider)
                                .prescribeDipsiMntOrInsulin(
                                  log: latest,
                                  patientName: bundle.summary.profile.fullName,
                                  phcCenter: bundle.summary.phcCenter,
                                  ashaWorkerName: bundle.summary.ashaWorkerName,
                                  fcmToken: bundle.summary.profile.fcmToken,
                                );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'DIPSI MNT / Metformin-Insulin review prescribed for ${bundle.summary.profile.fullName}.',
                                  ),
                                ),
                              );
                            }
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: isPrescribed
                          ? ClinicalTheme.safeGreen
                          : (latest.gdmRiskTier == GdmRiskTier.gdmInsulinReview
                              ? ClinicalTheme.p0Red
                              : ClinicalTheme.primaryTeal),
                      foregroundColor: isPrescribed ||
                              latest.gdmRiskTier != GdmRiskTier.gdmInsulinReview
                          ? Colors.black
                          : Colors.white,
                    ),
                    icon: Icon(
                      isPrescribed
                          ? Icons.verified_rounded
                          : Icons.medication_liquid_rounded,
                      size: 16,
                    ),
                    label: Text(
                      isPrescribed
                          ? 'DIPSI MNT / Insulin Review Prescribed'
                          : 'Prescribe DIPSI Medical Nutrition Therapy (MNT) / Metformin-Insulin Review',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  _MetabolicBadge(
                    label: 'Fasting Glucose',
                    value: '${latest.fastingGlucoseMgDl.round()} mg/dL',
                    color: latest.fastingGlucoseMgDl >= 95
                        ? ClinicalTheme.p0Red
                        : ClinicalTheme.safeGreen,
                  ),
                  _MetabolicBadge(
                    label: '2h-PP Glucose',
                    value: '${latest.postprandial2hMgDl.round()} mg/dL',
                    color: latest.postprandial2hMgDl >= 120
                        ? ClinicalTheme.p0Red
                        : ClinicalTheme.safeGreen,
                  ),
                  _MetabolicBadge(
                    label: 'TSH (Thyroid)',
                    value: '${latest.tshMiuL.toStringAsFixed(1)} mIU/L',
                    color: latest.tshMiuL > 3.0
                        ? ClinicalTheme.p1Amber
                        : ClinicalTheme.accentBlue,
                  ),
                  _MetabolicBadge(
                    label: 'Dietary Adherence',
                    value: '${latest.dietaryAdherenceScore.round()}%',
                    color: latest.dietaryAdherenceScore < 70
                        ? ClinicalTheme.p1Amber
                        : ClinicalTheme.primaryTeal,
                  ),
                  if (latest.ogtt75gFlag)
                    const _MetabolicBadge(
                      label: '75g OGTT',
                      value: 'DIPSI Positive',
                      color: ClinicalTheme.p0Red,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ClinicalTheme.bgElevated,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ClinicalTheme.borderSubtle),
                ),
                child: SizedBox(
                  height: 195,
                  child: LineChart(
                    LineChartData(
                      minY: 60,
                      maxY: 210,
                      gridData: FlGridData(
                        show: true,
                        horizontalInterval: 30,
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
                            interval: 30,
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
                              if (idx < 0 || idx >= logs.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 5),
                                child: Text(
                                  DateFormat('MMM d').format(logs[idx].recordedAt.toLocal()),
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
                      extraLinesData: ExtraLinesData(
                        horizontalLines: [
                          HorizontalLine(
                            y: 95,
                            color: ClinicalTheme.accentBlue.withValues(alpha: 0.55),
                            strokeWidth: 1,
                            dashArray: [4, 4],
                            label: HorizontalLineLabel(
                              show: true,
                              alignment: Alignment.topRight,
                              style: const TextStyle(
                                color: ClinicalTheme.accentBlue,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                              labelResolver: (_) => 'Fasting < 95',
                            ),
                          ),
                          HorizontalLine(
                            y: 120,
                            color: ClinicalTheme.p0Red.withValues(alpha: 0.55),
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
                              labelResolver: (_) => '2h-PP DIPSI < 120',
                            ),
                          ),
                        ],
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: logs
                              .asMap()
                              .entries
                              .map((e) => FlSpot(e.key.toDouble(), e.value.fastingGlucoseMgDl))
                              .toList(),
                          isCurved: true,
                          color: ClinicalTheme.accentBlue,
                          barWidth: 2.6,
                          dotData: const FlDotData(show: true),
                        ),
                        LineChartBarData(
                          spots: logs
                              .asMap()
                              .entries
                              .map((e) => FlSpot(e.key.toDouble(), e.value.postprandial2hMgDl))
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

class _MetabolicBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetabolicBadge({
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
