import 'dart:async';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/clinical_theme.dart';
import '../providers/fetal_womb_twin_providers.dart';
import 'fetal_womb_3d_viewport.dart';

class DoctorFetalWombTwinPanel extends ConsumerStatefulWidget {
  const DoctorFetalWombTwinPanel({super.key});

  @override
  ConsumerState<DoctorFetalWombTwinPanel> createState() =>
      _DoctorFetalWombTwinPanelState();
}

class _DoctorFetalWombTwinPanelState
    extends ConsumerState<DoctorFetalWombTwinPanel> {
  int _selectedIndex = -1;
  bool _isPlaying = false;
  Timer? _replayTimer;
  double _uterineTransparency = 0.45;
  bool _showPercentileGhost = true;
  FetalPresentation? _presentationOverride;
  String? _lastPatientId;

  @override
  void dispose() {
    _replayTimer?.cancel();
    super.dispose();
  }

  void _togglePlay(int totalSteps) {
    if (totalSteps <= 1) return;
    if (_isPlaying) {
      _replayTimer?.cancel();
      setState(() => _isPlaying = false);
      return;
    }
    setState(() => _isPlaying = true);
    _replayTimer = Timer.periodic(const Duration(milliseconds: 1100), (_) {
      if (!mounted) return;
      setState(() {
        final next = (_selectedIndex + 1) % totalSteps;
        _selectedIndex = next;
      });
    });
  }

  void _openFullScreenModal(
    BuildContext context,
    List<FetalWombTwinSnapshot> timeline,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: ClinicalTheme.bgSurface,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('3D Fetal & Womb Digital Twin — Fullscreen Inspector'),
            actions: [
              IconButton(
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: _buildPanelContent(context, timeline, viewportHeight: 460),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final timelineAsync = ref.watch(selectedPatientFetalWombTimelineProvider);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ClinicalTheme.borderSubtle),
      ),
      child: timelineAsync.when(
        loading: () => const SizedBox(
          height: 220,
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => Text('Fetal & Womb Twin error: $e'),
        data: (timeline) {
          if (timeline.isEmpty) {
            return const Text('No longitudinal fetal twin snapshots available.');
          }
          if (_lastPatientId != timeline.first.patientId ||
              _selectedIndex < 0 ||
              _selectedIndex >= timeline.length) {
            _lastPatientId = timeline.first.patientId;
            // Default to latest observed (or last) snapshot
            final nonProjected = timeline.lastIndexWhere((s) => !s.isProjectedForecast);
            _selectedIndex = nonProjected >= 0 ? nonProjected : timeline.length - 1;
            _presentationOverride = null;
          }
          return _buildPanelContent(context, timeline, isInline: true);
        },
      ),
    );
  }

  Widget _buildPanelContent(
    BuildContext context,
    List<FetalWombTwinSnapshot> timeline, {
    double viewportHeight = 310,
    bool isInline = false,
  }) {
    final active = timeline[_selectedIndex];
    final effectivePresentation =
        _presentationOverride ?? active.fetalPresentation;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.view_in_ar_rounded,
                color: ClinicalTheme.primaryTeal, size: 22),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                '3D Fetal & Womb Digital Twin Inspector (Hadlock / INTERGROWTH-21st)',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: ClinicalTheme.textPrimary,
                ),
              ),
            ),
            if (isInline)
              IconButton(
                tooltip: 'Expand Fullscreen 3D Inspector',
                onPressed: () => _openFullScreenModal(context, timeline),
                icon: const Icon(Icons.open_in_full_rounded, size: 18),
              ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final sideBySide = constraints.maxWidth >= 900;
            final viewportAndControls = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FetalWomb3dViewport(
                  snapshot: active,
                  presentationOverride: effectivePresentation,
                  uterineTransparency: _uterineTransparency,
                  showPercentileGhost: _showPercentileGhost,
                  height: viewportHeight,
                ),
                const SizedBox(height: 12),
                _buildReplayAndControls(timeline, active, effectivePresentation),
              ],
            );

            final growthChartAndMetrics = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHadlockGrowthChart(timeline, active),
                const SizedBox(height: 12),
                _buildBiometryGrid(active),
              ],
            );

            if (sideBySide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: viewportAndControls),
                  const SizedBox(width: 16),
                  Expanded(flex: 5, child: growthChartAndMetrics),
                ],
              );
            }
            return Column(
              children: [
                viewportAndControls,
                const SizedBox(height: 16),
                growthChartAndMetrics,
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildReplayAndControls(
    List<FetalWombTwinSnapshot> timeline,
    FetalWombTwinSnapshot active,
    FetalPresentation effectivePresentation,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ClinicalTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton.filledTonal(
                onPressed: () => _togglePlay(timeline.length),
                icon: Icon(
                  _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                ),
                tooltip: _isPlaying ? 'Pause Stage Replay' : 'Play Stage Replay',
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gestational Stage Replay: Week ${active.gestationalWeeks}'
                      '${active.isProjectedForecast ? ' (+72h Forecast)' : ''}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: ClinicalTheme.textPrimary,
                      ),
                    ),
                    if (timeline.length > 1)
                      Slider(
                        value: _selectedIndex.toDouble(),
                        min: 0,
                        max: (timeline.length - 1).toDouble(),
                        divisions: timeline.length - 1,
                        onChanged: (v) {
                          setState(() => _selectedIndex = v.round());
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            children: [
              const Text(
                'Uterine X-Ray:',
                style: TextStyle(fontSize: 11.5, color: ClinicalTheme.textSecondary),
              ),
              Expanded(
                child: Slider(
                  value: _uterineTransparency,
                  min: 0.0,
                  max: 0.95,
                  onChanged: (v) => setState(() => _uterineTransparency = v),
                ),
              ),
              Text(
                '${(_uterineTransparency * 100).round()}%',
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SegmentedButton<FetalPresentation>(
                segments: const [
                  ButtonSegment(
                    value: FetalPresentation.cephalic,
                    label: Text('Cephalic', style: TextStyle(fontSize: 11)),
                  ),
                  ButtonSegment(
                    value: FetalPresentation.breech,
                    label: Text('Breech', style: TextStyle(fontSize: 11)),
                  ),
                  ButtonSegment(
                    value: FetalPresentation.transverse,
                    label: Text('Transverse', style: TextStyle(fontSize: 11)),
                  ),
                ],
                selected: {effectivePresentation},
                onSelectionChanged: (sel) {
                  setState(() => _presentationOverride = sel.first);
                },
              ),
              FilterChip(
                label: const Text(
                  'Overlay INTERGROWTH-21st 50th-Percentile Ghost',
                  style: TextStyle(fontSize: 11),
                ),
                selected: _showPercentileGhost,
                onSelected: (v) => setState(() => _showPercentileGhost = v),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHadlockGrowthChart(
    List<FetalWombTwinSnapshot> timeline,
    FetalWombTwinSnapshot active,
  ) {
    final minWeek = timeline.first.gestationalWeeks.toDouble();
    final maxWeek = timeline.last.gestationalWeeks.toDouble();

    final p10Spots = <FlSpot>[];
    final p50Spots = <FlSpot>[];
    final p90Spots = <FlSpot>[];
    for (var w = minWeek.toInt(); w <= maxWeek.toInt(); w += 2) {
      p10Spots.add(FlSpot(w.toDouble(), HadlockReference.efw10thGrams(w)));
      p50Spots.add(FlSpot(w.toDouble(), HadlockReference.efw50thGrams(w)));
      p90Spots.add(FlSpot(w.toDouble(), HadlockReference.efw90thGrams(w)));
    }
    if (p50Spots.last.x != maxWeek) {
      p10Spots.add(FlSpot(maxWeek, HadlockReference.efw10thGrams(maxWeek.toInt())));
      p50Spots.add(FlSpot(maxWeek, HadlockReference.efw50thGrams(maxWeek.toInt())));
      p90Spots.add(FlSpot(maxWeek, HadlockReference.efw90thGrams(maxWeek.toInt())));
    }

    final actualSpots = timeline
        .map((s) => FlSpot(s.gestationalWeeks.toDouble(), s.estimatedFetalWeightGrams))
        .toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ClinicalTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Hadlock EFW vs 10th / 50th / 90th Percentiles',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: ClinicalTheme.textPrimary,
                ),
              ),
              Text(
                'Grams (g)',
                style: TextStyle(fontSize: 11, color: ClinicalTheme.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 210,
            child: LineChart(
              LineChartData(
                minX: minWeek,
                maxX: maxWeek == minWeek ? minWeek + 1 : maxWeek,
                minY: 0,
                maxY: 4200,
                gridData: const FlGridData(show: true),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 22,
                      getTitlesWidget: (v, _) => Text(
                        'W${v.toInt()}',
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: p90Spots,
                    isCurved: true,
                    color: Colors.grey.withValues(alpha: 0.45),
                    barWidth: 1.4,
                    dashArray: [5, 4],
                    dotData: const FlDotData(show: false),
                  ),
                  LineChartBarData(
                    spots: p50Spots,
                    isCurved: true,
                    color: Colors.cyanAccent.withValues(alpha: 0.65),
                    barWidth: 1.8,
                    dashArray: [6, 4],
                    dotData: const FlDotData(show: false),
                  ),
                  LineChartBarData(
                    spots: p10Spots,
                    isCurved: true,
                    color: ClinicalTheme.p1Amber.withValues(alpha: 0.55),
                    barWidth: 1.4,
                    dashArray: [5, 4],
                    dotData: const FlDotData(show: false),
                  ),
                  LineChartBarData(
                    spots: actualSpots,
                    isCurved: true,
                    color: ClinicalTheme.primaryTeal,
                    barWidth: 3.2,
                    dotData: const FlDotData(show: true),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            active.clinicalStageNotes,
            style: const TextStyle(
              fontSize: 12,
              color: ClinicalTheme.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBiometryGrid(FetalWombTwinSnapshot active) {
    final perfPct = (active.placentalPerfusionScore * 100).round();
    final perfColor = active.placentalPerfusionScore >= 0.78
        ? ClinicalTheme.safeGreen
        : (active.placentalPerfusionScore >= 0.60
            ? ClinicalTheme.p1Amber
            : ClinicalTheme.p0Red);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _StatPill(label: 'BPD', value: '${active.biparietalDiameterMm.round()} mm'),
        _StatPill(label: 'HC', value: '${active.headCircumferenceMm.round()} mm'),
        _StatPill(label: 'AC', value: '${active.abdominalCircumferenceMm.round()} mm'),
        _StatPill(label: 'FL', value: '${active.femurLengthMm.round()} mm'),
        _StatPill(
          label: 'AFI',
          value: '${active.amnioticFluidIndexCm.toStringAsFixed(1)} cm',
        ),
        _StatPill(
          label: 'Placental Perfusion',
          value: '$perfPct%',
          color: perfColor,
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _StatPill({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? ClinicalTheme.textPrimary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: (color ?? ClinicalTheme.borderSubtle).withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: ClinicalTheme.textSecondary),
          ),
          Text(
            value,
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: c),
          ),
        ],
      ),
    );
  }
}
