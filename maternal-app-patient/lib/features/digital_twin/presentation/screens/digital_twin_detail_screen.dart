import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_decision_support_banner.dart';
import 'package:chiguru_app_interface/features/fetal_womb_twin/presentation/screens/fetal_womb_twin_screen.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/features/asha/presentation/widgets/asha_cohort_banner.dart';
import 'package:chiguru_app_interface/features/digital_twin/domain/digital_twin_snapshot.dart';
import 'package:chiguru_app_interface/features/digital_twin/services/digital_twin_service.dart';
import 'package:chiguru_app_interface/features/digital_twin/services/user_digital_twin_repository.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class DigitalTwinDetailScreen extends StatefulWidget {
  final DigitalTwinAssessment? initialAssessment;

  const DigitalTwinDetailScreen({super.key, this.initialAssessment});

  @override
  State<DigitalTwinDetailScreen> createState() =>
      _DigitalTwinDetailScreenState();
}

class _DigitalTwinDetailScreenState extends State<DigitalTwinDetailScreen> {
  DigitalTwinAssessment? _assessment;
  UserDigitalTwinState? _repoState;
  bool _loading = false;

  // Quick interactive overrides to test multimodal / masked inference live
  double? _overrideSys;
  double? _overrideDia;
  double? _overrideHrAnomaly;
  double? _overrideSubjective;

  @override
  void initState() {
    super.initState();
    _assessment = widget.initialAssessment;
    UserDigitalTwinRepository.instance.addListener(_onRepoUpdate);
    if (_assessment == null) {
      final uid = LocalAuthService.effectivePatientId ?? 'local_patient';
      _repoState = UserDigitalTwinRepository.instance.stateFor(uid);
      _assessment = _repoState?.assessment;
      if (_assessment == null) {
        _recompute(syncToCloud: false);
      }
      UserDigitalTwinRepository.instance.bindUser(uid);
    }
  }

  @override
  void dispose() {
    UserDigitalTwinRepository.instance.removeListener(_onRepoUpdate);
    super.dispose();
  }

  void _onRepoUpdate() {
    if (!mounted || widget.initialAssessment != null) return;
    final uid = LocalAuthService.effectivePatientId ?? 'local_patient';
    final next = UserDigitalTwinRepository.instance.stateFor(uid);
    if (next != null) {
      setState(() {
        _repoState = next;
        _assessment = next.assessment;
      });
    }
  }

  Future<void> _recompute({bool syncToCloud = true}) async {
    setState(() => _loading = true);
    final patientId = LocalAuthService.effectivePatientId ?? 'local_patient';
    final res = await DigitalTwinService.instance.evaluatePatient(
      patientId: patientId,
      currentSystolic: _overrideSys,
      currentDiastolic: _overrideDia,
      hrAnomalyScore: _overrideHrAnomaly,
      subjectiveScore: _overrideSubjective,
      syncToCloud: syncToCloud,
    );
    if (!mounted) return;
    setState(() {
      _assessment = res;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final assessment = _assessment;
    final forecast = assessment?.forecast;
    final baseline = assessment?.baseline;

    return Scaffold(
      bottomNavigationBar: const ClinicalDecisionSupportBanner(),
      appBar: AppBar(
        title: const Text('Multimodal Digital Twin'),
        actions: [
          IconButton(
            tooltip: '4D Fetal & Womb Twin',
            icon: const Icon(Icons.view_in_ar_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FetalWombTwinScreen(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Recompute & Sync',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loading ? null : () => _recompute(syncToCloud: true),
          ),
        ],
      ),
      body: _loading && assessment == null
          ? const Center(child: CircularProgressIndicator())
          : forecast == null || baseline == null
              ? const Center(child: Text('Unable to load Digital Twin forecast'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AshaCohortBanner(),
                      if (_repoState != null) ...[
                        _buildAttributionBanner(_repoState!),
                        const SizedBox(height: 12),
                        _buildOrganSystemsCard(_repoState!),
                        const SizedBox(height: 12),
                      ],
                      _buildModalityBanner(forecast, assessment!.usedNativeTflite),
                      const SizedBox(height: 16),
                      _buildBaselineComparisonCard(baseline, assessment.input),
                      const SizedBox(height: 16),
                      _buildTrajectoryChartCard(forecast),
                      const SizedBox(height: 16),
                      _buildContributingFactorsCard(forecast),
                      const SizedBox(height: 16),
                      _buildSimulationPanel(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildAttributionBanner(UserDigitalTwinState state) {
    final isNewUser = !state.hasRecords;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isNewUser
            ? AppColors.accentLight
            : AppColors.tealLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (isNewUser ? AppColors.accent : AppColors.tealAccent)
              .withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isNewUser ? Icons.info_outline_rounded : Icons.sync_rounded,
            size: 18,
            color: isNewUser ? AppColors.accent : AppColors.tealAccent,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isNewUser
                      ? 'New Profile — Log Vitals or Sync ESP32 to Personalize'
                      : 'Latest Backend Change Attribution',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  state.latestChangeAttribution,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrganSystemsCard(UserDigitalTwinState state) {
    return Card(
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Maternal Organ-System Status',
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  'Fetal Triage: ${state.fetalTriageStatus}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: state.organSystems.entries.map((entry) {
                final color = switch (entry.value) {
                  OrganRiskTier.elevatedRisk => AppColors.riskCriticalP0,
                  OrganRiskTier.watch => AppColors.riskWatch,
                  OrganRiskTier.normal => AppColors.riskNormal,
                };
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: color.withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    '${entry.key}: ${entry.value.label}',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModalityBanner(
    DigitalTwinForecast forecast,
    bool usedNativeTflite,
  ) {
    final complete = forecast.activeModalityCount >= forecast.totalModalityCount;
    final color = complete ? AppColors.tealAccent : Colors.indigo;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.sensors_rounded, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${forecast.activeModalityCount}/${forecast.totalModalityCount} inputs active — masked inference active',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  usedNativeTflite
                      ? 'On-device TFLite Residual MLP active'
                      : 'Cross-platform masked-feature inference active',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBaselineComparisonCard(
    RollingVitalsBaseline baseline,
    DigitalTwinInput input,
  ) {
    final curSys = input.systolicBp ?? baseline.meanSystolic;
    final curDia = input.diastolicBp ?? baseline.meanDiastolic;
    final driftColor =
        baseline.hasPersonalDriftAlert ? Colors.red.shade700 : AppColors.tealAccent;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Personal 7-Day Baseline vs. Current Drift',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _BaselineMetricBadge(
                    title: 'Personal Baseline',
                    value:
                        '${baseline.meanSystolic.toStringAsFixed(0)}/${baseline.meanDiastolic.toStringAsFixed(0)}',
                    subtitle: '${baseline.sampleCount} readings (7d)',
                    color: Colors.blueGrey,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _BaselineMetricBadge(
                    title: 'Current BP',
                    value: '${curSys.toStringAsFixed(0)}/${curDia.toStringAsFixed(0)}',
                    subtitle: 'mmHg',
                    color: driftColor,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _BaselineMetricBadge(
                    title: 'Personal Drift',
                    value:
                        '${baseline.bpDriftDelta >= 0 ? '+' : ''}${baseline.bpDriftDelta.toStringAsFixed(0)}',
                    subtitle: baseline.hasPersonalDriftAlert
                        ? 'DRIFT ALERT'
                        : 'Normal range',
                    color: driftColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrajectoryChartCard(DigitalTwinForecast forecast) {
    final peSpots = forecast.trajectoryPoints
        .map((p) => FlSpot(p.hoursAhead.toDouble(), p.preeclampsiaRisk))
        .toList();
    final ptSpots = forecast.trajectoryPoints
        .map((p) => FlSpot(p.hoursAhead.toDouble(), p.pretermRisk))
        .toList();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '72-Hour Preeclampsia & Preterm Trajectory',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _LegendDot(
                  color: Colors.redAccent,
                  label:
                      'Preeclampsia (${forecast.preeclampsiaRisk72h.toStringAsFixed(0)}%)',
                ),
                const SizedBox(width: 16),
                _LegendDot(
                  color: Colors.deepPurple,
                  label: 'Preterm (${forecast.pretermRisk72h.toStringAsFixed(0)}%)',
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 210,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: 72,
                  minY: 0,
                  maxY: 100,
                  gridData: const FlGridData(show: true, horizontalInterval: 25),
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
                        interval: 24,
                        getTitlesWidget: (val, _) => Text(
                          '+${val.toInt()}h',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 25,
                        reservedSize: 34,
                        getTitlesWidget: (val, _) => Text(
                          '${val.toInt()}%',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: peSpots,
                      isCurved: true,
                      color: Colors.redAccent,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                    ),
                    LineChartBarData(
                      spots: ptSpots,
                      isCurved: true,
                      color: Colors.deepPurple,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContributingFactorsCard(DigitalTwinForecast forecast) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Contributing Clinical Signals',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            for (final factor in forecast.contributingFactors)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.fiber_manual_record,
                      size: 10,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(factor)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimulationPanel() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Live Clinical Check & HR Anomaly Ingestion',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Test current systolic BP or external HR anomaly signal against the 7-day rolling baseline:',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  label: const Text('Simulate +18 mmHg Drift (132/86)'),
                  onPressed: () {
                    _overrideSys = 132;
                    _overrideDia = 86;
                    _overrideHrAnomaly = 0.65;
                    _overrideSubjective = 0.55;
                    _recompute(syncToCloud: true);
                  },
                ),
                ActionChip(
                  label: const Text('Reset to Saved 7d Vitals'),
                  onPressed: () {
                    _overrideSys = null;
                    _overrideDia = null;
                    _overrideHrAnomaly = null;
                    _overrideSubjective = null;
                    _recompute(syncToCloud: false);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BaselineMetricBadge extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;

  const _BaselineMetricBadge({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 11, color: Colors.black54)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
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
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
