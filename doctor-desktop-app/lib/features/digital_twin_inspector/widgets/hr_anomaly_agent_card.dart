import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/service_providers.dart';
import '../../../core/theme/clinical_theme.dart';
import '../../inspector/widgets/clinical_decision_support_footer.dart';
import '../models/hr_anomaly_alert.dart';
import '../providers/digital_twin_providers.dart';

/// Teammate 1 Live HR Anomaly & ESP32 Pulse Card (`hr_anomaly_alerts`).
class HrAnomalyAgentCard extends ConsumerWidget {
  final List<HrAnomalyAlert> alerts;

  const HrAnomalyAgentCard({super.key, required this.alerts});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localAckedIds = ref.watch(acknowledgedHrAlertIdsProvider);
    final latest = alerts.isNotEmpty ? alerts.first : null;
    final isAcked = latest != null &&
        (latest.acknowledged || localAckedIds.contains(latest.id));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: latest != null && !isAcked
              ? ClinicalTheme.p1Amber.withValues(alpha: 0.55)
              : ClinicalTheme.borderSubtle,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.monitor_heart_rounded,
                color: ClinicalTheme.p1Amber,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'ESP32 Pulse & HR Anomaly Agent (Teammate 1)',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: ClinicalTheme.textPrimary,
                  ),
                ),
              ),
              if (latest != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: (isAcked
                            ? ClinicalTheme.safeGreen
                            : ClinicalTheme.p1Amber)
                        .withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isAcked ? 'Acknowledged' : latest.patternType,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isAcked
                          ? ClinicalTheme.safeGreen
                          : ClinicalTheme.p1Amber,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (latest == null)
            const Text(
              'No active ESP32 heart-rate trend anomalies detected for this mother.',
              style: TextStyle(
                fontSize: 12.5,
                color: ClinicalTheme.textSecondary,
              ),
            )
          else ...[
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _MetricChip(
                  label: 'Current BPM',
                  value: '${latest.currentBpm.round()} bpm',
                  color: ClinicalTheme.p0Red,
                ),
                _MetricChip(
                  label: '7d Baseline',
                  value: '${latest.baselineBpm7d.round()} bpm',
                  color: ClinicalTheme.primaryTeal,
                ),
                _MetricChip(
                  label: 'Trend',
                  value: latest.trendDirection.toUpperCase(),
                  color: ClinicalTheme.p1Amber,
                ),
                _MetricChip(
                  label: 'Anomaly Score',
                  value: latest.anomalyScore.toStringAsFixed(2),
                  color: ClinicalTheme.accentBlue,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              latest.explanation,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: ClinicalTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Non-diagnostic wearable trend signal — correlate with maternal BP, SpO2, and clinical exam.',
              style: TextStyle(
                fontSize: 11,
                fontStyle: FontStyle.italic,
                color: ClinicalTheme.textSecondary.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: isAcked
                    ? null
                    : () async {
                        ref
                            .read(acknowledgedHrAlertIdsProvider.notifier)
                            .update((s) => {...s, latest.id});
                        final doctorId = ref.read(activeDoctorIdProvider);
                        await ref
                            .read(supabaseDesktopServiceProvider)
                            .acknowledgeHrAnomalyAlert(
                              alertId: latest.id,
                              doctorId: doctorId,
                            );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'HR Trend Alert acknowledged by physician.',
                              ),
                            ),
                          );
                        }
                      },
                icon: Icon(
                  isAcked ? Icons.check_circle_rounded : Icons.done_all_rounded,
                  size: 16,
                ),
                label: Text(
                  isAcked
                      ? 'HR Trend Alert Acknowledged'
                      : 'Acknowledge HR Trend Alert',
                ),
              ),
            ),
          ],
          const ClinicalDecisionSupportFooter(
            moduleTag: 'ESP32 HR Anomaly Agent',
          ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetricChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: ClinicalTheme.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
