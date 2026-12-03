import 'dart:async';

import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_decision_support_banner.dart';
import 'package:chiguru_app_interface/features/asha/presentation/widgets/asha_cohort_banner.dart';
import 'package:chiguru_app_interface/features/pph_shock/services/pph_shock_analyzer_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class PphShockMonitorScreen extends StatefulWidget {
  const PphShockMonitorScreen({super.key});

  @override
  State<PphShockMonitorScreen> createState() => _PphShockMonitorScreenState();
}

class _PphShockMonitorScreenState extends State<PphShockMonitorScreen> {
  int _simStage = 0;
  bool _autoProgressing = false;
  bool _saved = false;
  Timer? _progressionTimer;

  List<double> _ppgPreview = [];
  PphShockAssessment? _assessment;

  @override
  void initState() {
    super.initState();
    _runStage(0, autoEscalate: false);
  }

  @override
  void dispose() {
    _progressionTimer?.cancel();
    super.dispose();
  }

  Future<void> _runStage(int stage, {bool autoEscalate = true}) async {
    final (ecg, ppg, sbp) =
        PphShockAnalyzerService.generateSimulatedDualWaveforms(stage: stage);
    final res = await PphShockAnalyzerService.instance.assessDualWaveforms(
      ecgSamples: ecg,
      ppgSamples: ppg,
      systolicBp: sbp,
      autoEscalateUrgent: autoEscalate,
    );
    if (!mounted) return;
    setState(() {
      _simStage = stage;
      _saved = false;
      _ppgPreview = ppg.take(220).toList();
      _assessment = res;
    });
  }

  void _toggleOccultProgression() {
    if (_autoProgressing) {
      _progressionTimer?.cancel();
      setState(() => _autoProgressing = false);
      return;
    }

    setState(() => _autoProgressing = true);
    int stage = 0;
    _runStage(0, autoEscalate: false);
    _progressionTimer?.cancel();
    _progressionTimer = Timer.periodic(const Duration(seconds: 2), (t) {
      stage++;
      if (stage > 3) {
        t.cancel();
        if (mounted) setState(() => _autoProgressing = false);
        return;
      }
      _runStage(stage, autoEscalate: true);
    });
  }

  Future<void> _saveAssessment() async {
    final a = _assessment;
    if (a == null || _saved) return;
    await PphShockAnalyzerService.instance.saveAndSync(a);
    if (!mounted) return;
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          a.riskTier.isUrgent
              ? 'P0 PPH Alert sent (blood units & oxytocin readiness)!'
              : 'PPH Compensatory Reserve synced to Doctor.',
        ),
        backgroundColor:
            a.riskTier.isUrgent ? Colors.red.shade700 : AppColors.tealAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = _assessment;
    final reserve = a?.compensatoryReserveScore ?? 100.0;
    final tierColor = switch (a?.riskTier) {
      PphRiskTier.criticalPph => Colors.red.shade800,
      PphRiskTier.preCrashWarning => Colors.deepOrange,
      PphRiskTier.earlyVasoconstriction => Colors.amber.shade800,
      _ => AppColors.tealAccent,
    };

    final ppgSpots = List.generate(
      _ppgPreview.length,
      (i) => FlSpot(i.toDouble(), _ppgPreview[i]),
    );

    return Scaffold(
      bottomNavigationBar: const ClinicalDecisionSupportBanner(),
      appBar: AppBar(
        title: const Text('Pre-Crash PPH Shock Monitor'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AshaCohortBanner(),
            if (a != null)
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: tierColor.withValues(alpha: 0.4)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 84,
                            height: 84,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CircularProgressIndicator(
                                  value: (reserve / 100.0).clamp(0.0, 1.0),
                                  strokeWidth: 8,
                                  color: tierColor,
                                  backgroundColor:
                                      tierColor.withValues(alpha: 0.14),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${reserve.toStringAsFixed(0)}%',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: tierColor,
                                      ),
                                    ),
                                    const Text(
                                      'Reserve',
                                      style: TextStyle(fontSize: 10),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Chip(
                                  label: Text(
                                    a.riskTier.displayLabel,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  backgroundColor: tierColor,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Shock Index: ${a.shockIndex} (HR ${a.heartRateBpm.toStringAsFixed(0)} / SBP ${a.systolicBp.toStringAsFixed(0)})',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600, fontSize: 13),
                                ),
                                Text(
                                  'Dicrotic Notch: ${a.dicroticNotchPresent ? 'Present' : 'Absent (vasoconstriction)'} • PI: ${a.ppgPerfusionIndex}',
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.black54),
                                ),
                                if (a.riskTier.isUrgent)
                                  Text(
                                    'Est. ${a.estimatedMinutesToDecompensation} min to decompensation',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red.shade700,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 14),
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'MAX30102 PPG Dicrotic Notch Morphology',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 150,
                      child: LineChart(
                        LineChartData(
                          titlesData: const FlTitlesData(show: false),
                          gridData: const FlGridData(show: true),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: ppgSpots.isEmpty
                                  ? const [FlSpot(0, 0), FlSpot(1, 0)]
                                  : ppgSpots,
                              isCurved: true,
                              color: tierColor,
                              barWidth: 2.5,
                              dotData: const FlDotData(show: false),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: _toggleOccultProgression,
              icon: Icon(_autoProgressing
                  ? Icons.stop_rounded
                  : Icons.play_circle_outline_rounded),
              label: Text(_autoProgressing
                  ? 'Stop PPH Progression Demo'
                  : 'Simulate Occult PPH Progression'),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    _autoProgressing ? Colors.red.shade600 : AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Stage 0: Stable'),
                  selected: _simStage == 0,
                  onSelected: (_) => _runStage(0, autoEscalate: false),
                ),
                ChoiceChip(
                  label: const Text('Stage 1: Early'),
                  selected: _simStage == 1,
                  onSelected: (_) => _runStage(1, autoEscalate: false),
                ),
                ChoiceChip(
                  label: const Text('Stage 2: Pre-Crash'),
                  selected: _simStage == 2,
                  onSelected: (_) => _runStage(2, autoEscalate: true),
                ),
                ChoiceChip(
                  label: const Text('Stage 3: Critical'),
                  selected: _simStage == 3,
                  onSelected: (_) => _runStage(3, autoEscalate: true),
                ),
              ],
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _saved || a == null ? null : _saveAssessment,
              icon: Icon(
                  _saved ? Icons.cloud_done_rounded : Icons.cloud_upload_rounded),
              label: Text(_saved ? 'Synced to Doctor' : 'Save & Sync PPH Report'),
            ),
          ],
        ),
      ),
    );
  }
}
