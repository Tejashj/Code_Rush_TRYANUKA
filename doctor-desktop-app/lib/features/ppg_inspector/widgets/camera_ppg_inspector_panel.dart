import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/clinical_theme.dart';
import '../providers/ppg_providers.dart';

class CameraPpgInspectorPanel extends ConsumerStatefulWidget {
  final double gestationalWeek;

  const CameraPpgInspectorPanel({
    super.key,
    required this.gestationalWeek,
  });

  @override
  ConsumerState<CameraPpgInspectorPanel> createState() =>
      _CameraPpgInspectorPanelState();
}

class _CameraPpgInspectorPanelState
    extends ConsumerState<CameraPpgInspectorPanel> {
  bool _zoomMorphology = true;

  @override
  Widget build(BuildContext context) {
    final ppgAsync = ref.watch(selectedPatientCameraPpgProvider);
    final verifiedIds = ref.watch(verifiedCameraPpgIdsProvider);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ClinicalTheme.borderSubtle),
      ),
      child: ppgAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('Error loading Camera-PPG trace: $e'),
        data: (readings) {
          if (readings.isEmpty) {
            return const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.waves_rounded, color: ClinicalTheme.p0Red, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Remote Camera-PPG Waveform & Vitals Inspector',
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
                  'No 20-second smartphone fingertip red-channel PPG recordings synced for this mother.',
                  style: TextStyle(color: ClinicalTheme.textMuted, fontSize: 13),
                ),
              ],
            );
          }

          final reading = readings.first;
          final isVerified = verifiedIds.contains(reading.id);
          final sqi = reading.signalQualityIndex;
          final sqiColor = sqi >= 0.80
              ? ClinicalTheme.safeGreen
              : (sqi >= 0.60 ? ClinicalTheme.p1Amber : ClinicalTheme.p0Red);

          final allSamples = reading.waveformSamples;
          final displayedSamples = _zoomMorphology && allSamples.length > 150
              ? allSamples.sublist(0, 150)
              : allSamples;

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
                      const Icon(Icons.waves_rounded, color: ClinicalTheme.p0Red, size: 19),
                      const SizedBox(width: 8),
                      const Flexible(
                        child: Text(
                          'Remote Camera-PPG Waveform & Vitals Inspector',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: ClinicalTheme.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: sqiColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: sqiColor.withValues(alpha: 0.45)),
                        ),
                        child: Text(
                          'SQI ${(sqi * 100).round()}%',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: sqiColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ChoiceChip(
                        label: const Text('5s Dicrotic Notch Zoom'),
                        selected: _zoomMorphology,
                        onSelected: (_) => setState(() => _zoomMorphology = true),
                      ),
                      ChoiceChip(
                        label: Text('Full 20s (${allSamples.length} pts)'),
                        selected: !_zoomMorphology,
                        onSelected: (_) => setState(() => _zoomMorphology = false),
                      ),
                      FilledButton.icon(
                        onPressed: isVerified
                            ? null
                            : () async {
                                await ref
                                    .read(cameraPpgPromotionProvider)
                                    .verifyAndPromote(
                                      reading: reading,
                                      gestationalWeek: widget.gestationalWeek,
                                    );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Camera-PPG vitals verified & promoted to clinical vitals log.',
                                      ),
                                    ),
                                  );
                                }
                              },
                        style: FilledButton.styleFrom(
                          backgroundColor: isVerified
                              ? ClinicalTheme.safeGreen
                              : ClinicalTheme.primaryTeal,
                          foregroundColor: Colors.black,
                        ),
                        icon: Icon(
                          isVerified ? Icons.verified_rounded : Icons.fact_check_rounded,
                          size: 16,
                        ),
                        label: Text(
                          isVerified
                              ? 'Verified in Clinical Vitals'
                              : 'Verify & Promote to Clinical Vitals',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Captured ${DateFormat('MMM d, HH:mm:ss').format(reading.recordedAt.toLocal())} • '
                '${allSamples.length} red-channel samples (20s @ 30Hz) • Inspect systolic upstroke & dicrotic notch before trusting cuffless estimates.',
                style: const TextStyle(fontSize: 11.5, color: ClinicalTheme.textSecondary),
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final sideBySide = constraints.maxWidth >= 820;
                  final chart = _WaveformChart(samples: displayedSamples);
                  final metrics = _DerivedVitalsCard(reading: reading);

                  if (sideBySide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: chart),
                        const SizedBox(width: 16),
                        Expanded(flex: 2, child: metrics),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      chart,
                      const SizedBox(height: 12),
                      metrics,
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WaveformChart extends StatelessWidget {
  final List<double> samples;

  const _WaveformChart({required this.samples});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ClinicalTheme.borderSubtle),
      ),
      child: SizedBox(
        height: 190,
        child: samples.isEmpty
            ? const Center(
                child: Text(
                  'No waveform samples available',
                  style: TextStyle(color: ClinicalTheme.textMuted),
                ),
              )
            : LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    getDrawingHorizontalLine: (_) => const FlLine(
                      color: ClinicalTheme.borderSubtle,
                      strokeWidth: 0.6,
                    ),
                    getDrawingVerticalLine: (_) => const FlLine(
                      color: ClinicalTheme.borderSubtle,
                      strokeWidth: 0.4,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: (samples.length / 4).clamp(15, 150).toDouble(),
                        getTitlesWidget: (v, _) => Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            '${(v / 30.0).toStringAsFixed(1)}s',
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
                  lineBarsData: [
                    LineChartBarData(
                      spots: samples
                          .asMap()
                          .entries
                          .map((e) => FlSpot(e.key.toDouble(), e.value))
                          .toList(),
                      isCurved: true,
                      color: ClinicalTheme.p0Red,
                      barWidth: 2.0,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: ClinicalTheme.p0Red.withValues(alpha: 0.1),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _DerivedVitalsCard extends StatelessWidget {
  final CameraPpgReading reading;

  const _DerivedVitalsCard({required this.reading});

  @override
  Widget build(BuildContext context) {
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
          const Text(
            'Derived Cuffless Vitals',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: ClinicalTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _DerivedBox(
                label: 'Heart Rate',
                value: '${reading.heartRateBpm.round()} BPM',
                color: ClinicalTheme.p0Red,
              ),
              _DerivedBox(
                label: 'HRV (RMSSD)',
                value: '${reading.hrvRmssdMs.toStringAsFixed(1)} ms',
                color: ClinicalTheme.violetAccent,
              ),
              _DerivedBox(
                label: 'Est. SpO₂',
                value: '${reading.estimatedSpo2.toStringAsFixed(1)}%',
                color: ClinicalTheme.primaryTeal,
              ),
              _DerivedBox(
                label: 'Est. BP',
                value:
                    '${reading.estimatedSystolicBp.round()}/${reading.estimatedDiastolicBp.round()} mmHg',
                color: ClinicalTheme.accentBlue,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DerivedBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _DerivedBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 145,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10.5, color: ClinicalTheme.textSecondary),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
