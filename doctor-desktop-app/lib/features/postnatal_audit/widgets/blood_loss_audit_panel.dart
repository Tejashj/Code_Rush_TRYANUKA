import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/clinical_theme.dart';
import '../../inspector/providers/inspector_providers.dart';
import '../providers/postnatal_audit_providers.dart';

class BloodLossAuditPanel extends ConsumerWidget {
  final PatientClinicalBundle bundle;

  const BloodLossAuditPanel({super.key, required this.bundle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(selectedPatientBloodLossProvider);
    final initiatedIds = ref.watch(pphBundleInitiatedIdsProvider);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ClinicalTheme.borderSubtle),
      ),
      child: logsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('Error loading blood loss audit: $e'),
        data: (logs) {
          if (logs.isEmpty) {
            return const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.water_drop_outlined, color: ClinicalTheme.p0Red, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Quantitative Blood-Loss (mL) PPH Audit',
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
                  'No postpartum gravimetric blood-loss logs recorded yet.',
                  style: TextStyle(color: ClinicalTheme.textMuted, fontSize: 13),
                ),
              ],
            );
          }

          final latest = logs.last;
          final isCrossed500 = latest.cumulative24hMl >= 500.0;
          final isCrossed1000 = latest.cumulative24hMl >= 1000.0;
          final isInitiated = initiatedIds.contains(latest.id);
          final alertColor = isCrossed500 ? ClinicalTheme.p0Red : ClinicalTheme.primaryTeal;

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
                      Icon(Icons.water_drop_rounded, color: alertColor, size: 19),
                      const SizedBox(width: 8),
                      const Flexible(
                        child: Text(
                          'Quantitative Blood-Loss (mL) PPH Audit',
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
                          color: alertColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: alertColor.withValues(alpha: 0.45)),
                        ),
                        child: Text(
                          '${latest.cumulative24hMl.round()} mL / 24h',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: alertColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  FilledButton.icon(
                    onPressed: isInitiated
                        ? null
                        : () async {
                            await ref
                                .read(postnatalActionDispatcherProvider)
                                .initiatePphBundle(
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
                                    'PPH Bundle (Uterotonics + TXA + Fluid Resuscitation) initiated for ${bundle.summary.profile.fullName}.',
                                  ),
                                ),
                              );
                            }
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: isInitiated
                          ? ClinicalTheme.safeGreen
                          : (isCrossed500
                              ? ClinicalTheme.p0Red
                              : ClinicalTheme.primaryTeal),
                      foregroundColor:
                          isInitiated || !isCrossed500 ? Colors.black : Colors.white,
                    ),
                    icon: Icon(
                      isInitiated ? Icons.verified_rounded : Icons.medical_services_rounded,
                      size: 16,
                    ),
                    label: Text(
                      isInitiated
                          ? 'PPH Bundle Initiated'
                          : 'Initiate PPH Bundle (Uterotonics + TXA + Fluid Resuscitation)',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Tag(
                    label: 'Lochia: ${latest.lochiaStage.displayLabel}',
                    color: isCrossed500 ? ClinicalTheme.p0Red : ClinicalTheme.accentBlue,
                  ),
                  _Tag(
                    label: latest.referenceCalibrated
                        ? 'Reference-Card Calibrated'
                        : 'Uncalibrated Pad Estimate',
                    color: latest.referenceCalibrated
                        ? ClinicalTheme.safeGreen
                        : ClinicalTheme.p1Amber,
                  ),
                  if (isCrossed1000)
                    const _Tag(
                      label: 'WHO >= 1000 mL (Cesarean PPH Threshold)',
                      color: ClinicalTheme.p0Red,
                    )
                  else if (isCrossed500)
                    const _Tag(
                      label: 'WHO >= 500 mL (Vaginal PPH Threshold Crossed)',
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
                  height: 185,
                  child: LineChart(
                    LineChartData(
                      minY: 0,
                      maxY: 1200,
                      gridData: FlGridData(
                        show: true,
                        horizontalInterval: 250,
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
                            reservedSize: 40,
                            interval: 250,
                            getTitlesWidget: (v, _) => Text(
                              '${v.toInt()}',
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
                                  DateFormat('HH:mm').format(logs[idx].capturedAt.toLocal()),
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
                            y: 500,
                            color: ClinicalTheme.p1Amber.withValues(alpha: 0.6),
                            strokeWidth: 1.2,
                            dashArray: [5, 5],
                            label: HorizontalLineLabel(
                              show: true,
                              alignment: Alignment.topRight,
                              style: const TextStyle(
                                color: ClinicalTheme.p1Amber,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                              labelResolver: (_) => 'WHO Vaginal 500 mL',
                            ),
                          ),
                          HorizontalLine(
                            y: 1000,
                            color: ClinicalTheme.p0Red.withValues(alpha: 0.55),
                            strokeWidth: 1.2,
                            dashArray: [4, 4],
                            label: HorizontalLineLabel(
                              show: true,
                              alignment: Alignment.topRight,
                              style: const TextStyle(
                                color: ClinicalTheme.p0Red,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                              labelResolver: (_) => 'WHO Cesarean 1000 mL',
                            ),
                          ),
                        ],
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: logs
                              .asMap()
                              .entries
                              .map((e) => FlSpot(e.key.toDouble(), e.value.cumulative24hMl))
                              .toList(),
                          isCurved: true,
                          color: alertColor,
                          barWidth: 2.8,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(
                            show: true,
                            color: alertColor.withValues(alpha: 0.14),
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

class _Tag extends StatelessWidget {
  final String label;
  final Color color;

  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: color),
      ),
    );
  }
}
