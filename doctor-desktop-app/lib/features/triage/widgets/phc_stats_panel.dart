import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/service_providers.dart';
import '../../../core/theme/clinical_theme.dart';
import '../providers/triage_providers.dart';

/// Right-hand PHC clinical triage summary & FCM outbound notification audit rail
/// (migrated & upgraded from legacy `StatsPanel`).
class PhcStatsPanel extends ConsumerWidget {
  const PhcStatsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(triageStatsProvider);
    final dispatchHistory = ref.watch(fcmDispatchHistoryProvider).valueOrNull ?? const [];

    return Container(
      width: 310,
      decoration: const BoxDecoration(
        color: ClinicalTheme.bgSurface,
        border: Border(
          left: BorderSide(color: ClinicalTheme.borderSubtle),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 18, 18, 12),
            child: Text(
              'PHC Triage Telemetry',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: ClinicalTheme.textPrimary,
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StatTile(
                    label: 'P0 Critical SOS',
                    value: '${stats.p0Count}',
                    subtitle: 'Immediate clinician action',
                    color: ClinicalTheme.p0Red,
                    icon: Icons.emergency_rounded,
                  ),
                  const SizedBox(height: 10),
                  _StatTile(
                    label: 'P1 High Priority',
                    value: '${stats.p1Count}',
                    subtitle: 'ESP32 / EPDS anomalies',
                    color: ClinicalTheme.p1Amber,
                    icon: Icons.warning_amber_rounded,
                  ),
                  const SizedBox(height: 10),
                  _StatTile(
                    label: 'P2 Moderate Watch',
                    value: '${stats.p2Count}',
                    subtitle: 'ASHA escalations & Rx flags',
                    color: ClinicalTheme.p2Yellow,
                    icon: Icons.visibility_outlined,
                  ),
                  const SizedBox(height: 10),
                  _StatTile(
                    label: 'Unassigned Alerts',
                    value: '${stats.unassignedCount}',
                    subtitle: '${stats.acknowledgedCount} acknowledged today',
                    color: ClinicalTheme.accentBlue,
                    icon: Icons.assignment_ind_outlined,
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'FCM Outbound Dispatches',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: ClinicalTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (dispatchHistory.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: ClinicalTheme.bgElevated,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: ClinicalTheme.borderSubtle),
                      ),
                      child: const Text(
                        'No Mother/ASHA notifications dispatched in this session yet.',
                        style: TextStyle(
                          fontSize: 12,
                          color: ClinicalTheme.textMuted,
                        ),
                      ),
                    )
                  else
                    ...dispatchHistory.take(5).map((d) {
                      final ts = DateFormat('HH:mm:ss').format(d.dispatchedAt.toLocal());
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: ClinicalTheme.bgElevated,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: d.success
                                ? ClinicalTheme.primaryTeal.withValues(alpha: 0.35)
                                : ClinicalTheme.p0Red.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  d.success ? Icons.check_circle_rounded : Icons.error_rounded,
                                  size: 13,
                                  color: d.success
                                      ? ClinicalTheme.primaryTeal
                                      : ClinicalTheme.p0Red,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    d.targetLabel,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: ClinicalTheme.textPrimary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  ts,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: ClinicalTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${d.simulated ? '[Demo Log] ' : ''}${d.title}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: ClinicalTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;
  final Color color;
  final IconData icon;

  const _StatTile({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: ClinicalTheme.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: ClinicalTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
