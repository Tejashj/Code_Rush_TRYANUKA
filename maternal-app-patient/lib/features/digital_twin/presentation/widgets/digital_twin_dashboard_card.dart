import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/features/digital_twin/domain/digital_twin_snapshot.dart';
import 'package:chiguru_app_interface/features/digital_twin/presentation/screens/digital_twin_detail_screen.dart';
import 'package:chiguru_app_interface/features/digital_twin/services/digital_twin_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

/// Compact Digital Twin summary card on [PatientDashboardScreen].
/// Automatically refreshes when an ASHA worker switches the active mother.
class DigitalTwinDashboardCard extends StatefulWidget {
  const DigitalTwinDashboardCard({super.key});

  @override
  State<DigitalTwinDashboardCard> createState() =>
      _DigitalTwinDashboardCardState();
}

class _DigitalTwinDashboardCardState extends State<DigitalTwinDashboardCard> {
  DigitalTwinAssessment? _assessment;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    LocalAuthService.activePatientNotifier.addListener(_loadForecast);
    _loadForecast();
  }

  @override
  void dispose() {
    LocalAuthService.activePatientNotifier.removeListener(_loadForecast);
    super.dispose();
  }

  Future<void> _loadForecast() async {
    if (!mounted) return;
    setState(() => _loading = true);
    final patientId = LocalAuthService.effectivePatientId ?? 'local_patient';
    final result = await DigitalTwinService.instance.evaluatePatient(
      patientId: patientId,
      syncToCloud: false,
    );
    if (!mounted) return;
    setState(() {
      _assessment = result;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final assessment = _assessment;
    final forecast = assessment?.forecast;
    final baseline = assessment?.baseline;

    final peak = forecast?.peakRisk72h ?? 0.0;
    final severity = RiskSeverity.fromScore(peak);
    final statusColor = switch (severity) {
      RiskSeverity.critical => Colors.red.shade700,
      RiskSeverity.high => Colors.deepOrange,
      RiskSeverity.moderate => Colors.amber.shade800,
      RiskSeverity.low => AppColors.tealAccent,
    };

    return Card(
      margin: EdgeInsets.zero,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: statusColor.withValues(alpha: 0.35)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DigitalTwinDetailScreen(initialAssessment: assessment),
            ),
          ).then((_) => _loadForecast());
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: _loading || forecast == null || baseline == null
              ? const SizedBox(
                  height: 92,
                  child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.auto_graph_rounded,
                            color: statusColor,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '72h Maternal-Fetal Digital Twin',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              Text(
                                '${forecast.activeModalityCount}/${forecast.totalModalityCount} inputs active — masked inference active',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: theme.colorScheme.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _RiskMiniTile(
                            label: 'Preeclampsia 72h',
                            value: '${forecast.preeclampsiaRisk72h.toStringAsFixed(0)}%',
                            color: RiskSeverity.fromScore(forecast.preeclampsiaRisk72h) ==
                                    RiskSeverity.low
                                ? AppColors.tealAccent
                                : statusColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _RiskMiniTile(
                            label: 'Preterm 72h',
                            value: '${forecast.pretermRisk72h.toStringAsFixed(0)}%',
                            color: RiskSeverity.fromScore(forecast.pretermRisk72h) ==
                                    RiskSeverity.low
                                ? AppColors.tealAccent
                                : Colors.deepOrange,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _RiskMiniTile(
                            label: 'BP Drift',
                            value:
                                '${baseline.bpDriftDelta >= 0 ? '+' : ''}${baseline.bpDriftDelta.toStringAsFixed(0)} mmHg',
                            color: baseline.hasPersonalDriftAlert
                                ? Colors.red.shade700
                                : Colors.indigo,
                          ),
                        ),
                      ],
                    ),
                    if (baseline.hasPersonalDriftAlert) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.trending_up_rounded,
                              size: 16,
                              color: Colors.red.shade700,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Personal BP drift detected vs ${baseline.meanSystolic.toStringAsFixed(0)}/${baseline.meanDiastolic.toStringAsFixed(0)} mmHg 7-day baseline',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.red.shade800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _RiskMiniTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _RiskMiniTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: Colors.black54),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
