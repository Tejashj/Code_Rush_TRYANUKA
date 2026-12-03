import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/extensions/chiguru_shared_extensions.dart';
import '../../../core/theme/clinical_theme.dart';
import '../../inspector/providers/inspector_providers.dart';
import '../providers/nst_providers.dart';

class RemoteNstStripPanel extends ConsumerWidget {
  final PatientClinicalBundle bundle;

  const RemoteNstStripPanel({super.key, required this.bundle});

  Color _classColor(NstClassification cls) => switch (cls) {
        NstClassification.decelerationAlert => ClinicalTheme.p0Red,
        NstClassification.sinusoidal => ClinicalTheme.p0Red,
        NstClassification.nonReactive => ClinicalTheme.p1Amber,
        NstClassification.reactive => ClinicalTheme.safeGreen,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nstAsync = ref.watch(selectedPatientNstProvider);
    final acknowledgedIds = ref.watch(acknowledgedNstIdsProvider);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ClinicalTheme.borderSubtle),
      ),
      child: nstAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('Error loading NST strip: $e'),
        data: (strips) {
          if (strips.isEmpty) {
            return const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.monitor_heart_outlined, color: ClinicalTheme.accentBlue, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Remote 20-Min NST Strip & Fetal Variability Viewer',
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
                  'No 20-minute Doppler NST strip recorded for this mother yet.',
                  style: TextStyle(color: ClinicalTheme.textMuted, fontSize: 13),
                ),
              ],
            );
          }

          final strip = strips.first;
          final classColor = _classColor(strip.nstClassification);
          final isAck = acknowledgedIds.contains(strip.id);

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
                      Icon(Icons.child_care_rounded, color: classColor, size: 19),
                      const SizedBox(width: 8),
                      const Flexible(
                        child: Text(
                          'Remote 20-Min NST Strip & Fetal Variability Viewer',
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
                          color: classColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: classColor.withValues(alpha: 0.45)),
                        ),
                        child: Text(
                          strip.nstClassification.displayLabel.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: classColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  FilledButton.icon(
                    onPressed: isAck
                        ? null
                        : () async {
                            await ref
                                .read(nstOrderDispatcherProvider)
                                .acknowledgeAndOrderPrep(
                                  strip: strip,
                                  patientName: bundle.summary.profile.fullName,
                                  phcCenter: bundle.summary.phcCenter,
                                  ashaWorkerName: bundle.summary.ashaWorkerName,
                                  fcmToken: bundle.summary.profile.fcmToken,
                                );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'NST acknowledged & Emergency Ultrasound / Delivery Prep ordered for ${bundle.summary.profile.fullName}.',
                                  ),
                                ),
                              );
                            }
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: isAck
                          ? ClinicalTheme.safeGreen
                          : (strip.nstClassification ==
                                  NstClassification.decelerationAlert
                              ? ClinicalTheme.p0Red
                              : ClinicalTheme.primaryTeal),
                      foregroundColor: isAck ||
                              strip.nstClassification !=
                                  NstClassification.decelerationAlert
                          ? Colors.black
                          : Colors.white,
                    ),
                    icon: Icon(
                      isAck ? Icons.verified_rounded : Icons.local_hospital_rounded,
                      size: 16,
                    ),
                    label: Text(
                      isAck
                          ? 'NST Acknowledged • Prep Ordered'
                          : 'Acknowledge NST & Order Emergency Ultrasound / Delivery Prep',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              if (strip.isSimulatedSource) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: ClinicalTheme.p1Amber.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: ClinicalTheme.p1Amber.withValues(alpha: 0.45),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.science_outlined, color: ClinicalTheme.p1Amber, size: 16),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Simulated Prototype Telemetry: FHR trace generated by field Doppler prototype simulator. Verify with bedside CTG before operative intervention.',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFFFE0B2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  _NstMetricBadge(
                    label: 'Baseline FHR',
                    value: '${strip.baselineFhrBpm.round()} bpm',
                    color: ClinicalTheme.accentBlue,
                  ),
                  _NstMetricBadge(
                    label: 'STV (Variability)',
                    value: '${strip.shortTermVariabilityMs.toStringAsFixed(1)} ms',
                    color: strip.shortTermVariabilityMs < 5.0
                        ? ClinicalTheme.p0Red
                        : ClinicalTheme.safeGreen,
                  ),
                  _NstMetricBadge(
                    label: 'Accelerations',
                    value: '${strip.accelerationsCount}',
                    color: ClinicalTheme.primaryTeal,
                  ),
                  _NstMetricBadge(
                    label: 'Decelerations',
                    value: '${strip.decelerationsCount}',
                    color: strip.decelerationsCount > 0
                        ? ClinicalTheme.p0Red
                        : ClinicalTheme.safeGreen,
                  ),
                  _NstMetricBadge(
                    label: 'Recorded',
                    value: DateFormat('MMM d, HH:mm').format(strip.recordedAt.toLocal()),
                    color: ClinicalTheme.textSecondary,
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
                  height: 205,
                  child: strip.fhrTraceBpm.isEmpty
                      ? const Center(
                          child: Text(
                            'No FHR trace samples',
                            style: TextStyle(color: ClinicalTheme.textMuted),
                          ),
                        )
                      : LineChart(
                          LineChartData(
                            minY: 70,
                            maxY: 200,
                            rangeAnnotations: RangeAnnotations(
                              horizontalRangeAnnotations: [
                                HorizontalRangeAnnotation(
                                  y1: 110,
                                  y2: 160,
                                  color: ClinicalTheme.safeGreen.withValues(alpha: 0.1),
                                ),
                              ],
                            ),
                            gridData: FlGridData(
                              show: true,
                              horizontalInterval: 20,
                              verticalInterval: 8,
                              getDrawingHorizontalLine: (_) => const FlLine(
                                color: ClinicalTheme.borderSubtle,
                                strokeWidth: 0.6,
                              ),
                              getDrawingVerticalLine: (_) => const FlLine(
                                color: ClinicalTheme.borderSubtle,
                                strokeWidth: 0.5,
                              ),
                            ),
                            titlesData: FlTitlesData(
                              topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 34,
                                  interval: 20,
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
                                  interval: 8,
                                  getTitlesWidget: (v, _) => Padding(
                                    padding: const EdgeInsets.only(top: 5),
                                    child: Text(
                                      '${(v * 0.5).toStringAsFixed(0)}m',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: ClinicalTheme.textMuted,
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
                                  y: 110,
                                  color: ClinicalTheme.safeGreen.withValues(alpha: 0.45),
                                  strokeWidth: 1,
                                  dashArray: [4, 4],
                                ),
                                HorizontalLine(
                                  y: 160,
                                  color: ClinicalTheme.safeGreen.withValues(alpha: 0.45),
                                  strokeWidth: 1,
                                  dashArray: [4, 4],
                                ),
                              ],
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                spots: strip.fhrTraceBpm
                                    .asMap()
                                    .entries
                                    .map((e) => FlSpot(e.key.toDouble(), e.value))
                                    .toList(),
                                isCurved: true,
                                color: classColor,
                                barWidth: 2.5,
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

class _NstMetricBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _NstMetricBadge({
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
