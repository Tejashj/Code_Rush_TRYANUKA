import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/extensions/chiguru_shared_extensions.dart';
import '../../../core/providers/service_providers.dart';
import '../../../core/theme/clinical_theme.dart';
import '../../kick_contraction_monitor/providers/kick_contraction_providers.dart';
import '../../postnatal_audit/providers/postnatal_audit_providers.dart';
import '../../pph_console/providers/pph_providers.dart';
import '../providers/triage_providers.dart';
import '../widgets/phc_stats_panel.dart';
import '../widgets/triage_alert_card.dart';

class TriageQueueView extends ConsumerWidget {
  const TriageQueueView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredAsync = ref.watch(filteredTriageAlertsProvider);
    final doctors = ref.watch(doctorsRosterProvider).valueOrNull ?? const [];
    final selectedSeverity = ref.watch(triageSeverityFilterProvider);
    final showAck = ref.watch(triageShowAcknowledgedProvider);
    final fetalLaborFlags = ref.watch(fetalLaborTriageAlertsProvider);
    final urgentPph = ref.watch(urgentPphAssessmentsProvider);
    final bloodLossAlerts = ref.watch(bloodLossTriageAlertsProvider);

    return Row(
      children: [
        Expanded(
          child: Column(
            children: [
              _TriageFilterBar(
                selectedSeverity: selectedSeverity,
                showAcknowledged: showAck,
                onSelectSeverity: (sev) =>
                    ref.read(triageSeverityFilterProvider.notifier).state = sev,
                onToggleShowAck: (val) =>
                    ref.read(triageShowAcknowledgedProvider.notifier).state = val,
                onRefresh: () => ref.read(triageAlertsProvider.notifier).refresh(),
                onSimulateP0: () =>
                    ref.read(triageAlertsProvider.notifier).simulateIncomingP0Alert(),
              ),
              if (urgentPph.isNotEmpty)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: ClinicalTheme.p0Red.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: ClinicalTheme.p0Red.withValues(alpha: 0.55),
                    ),
                  ),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Icon(
                        Icons.bloodtype_rounded,
                        color: ClinicalTheme.p0Red,
                        size: 18,
                      ),
                      const Text(
                        'P0 PPH Compensatory Reserve Warning:',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: ClinicalTheme.p0Red,
                        ),
                      ),
                      ...urgentPph.map((a) {
                        return ActionChip(
                          backgroundColor: ClinicalTheme.p0Red.withValues(alpha: 0.18),
                          side: BorderSide(
                            color: ClinicalTheme.p0Red.withValues(alpha: 0.5),
                          ),
                          label: Text(
                            '${a.patientId} • CRI ${a.compensatoryReserveScore.round()}/100 • SI ${a.shockIndex.toStringAsFixed(2)} (~${a.estimatedMinutesToDecompensation}m)',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          onPressed: () {
                            ref.read(selectedPatientIdProvider.notifier).state =
                                a.patientId;
                            ref.read(activeNavigationIndexProvider.notifier).state = 2;
                          },
                        );
                      }),
                    ],
                  ),
                ),
              if (bloodLossAlerts.isNotEmpty)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: ClinicalTheme.p0Red.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: ClinicalTheme.p0Red.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Icon(
                        Icons.water_drop_rounded,
                        color: ClinicalTheme.p0Red,
                        size: 18,
                      ),
                      const Text(
                        'Quantitative Blood-Loss >= 500 mL:',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: ClinicalTheme.p0Red,
                        ),
                      ),
                      ...bloodLossAlerts.map((log) {
                        return ActionChip(
                          backgroundColor: ClinicalTheme.p0Red.withValues(alpha: 0.18),
                          side: BorderSide(
                            color: ClinicalTheme.p0Red.withValues(alpha: 0.45),
                          ),
                          label: Text(
                            '${log.patientId} • ${log.cumulative24hMl.round()} mL (${log.lochiaStage.displayLabel})',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          onPressed: () {
                            ref.read(selectedPatientIdProvider.notifier).state =
                                log.patientId;
                            ref.read(activeNavigationIndexProvider.notifier).state = 2;
                          },
                        );
                      }),
                    ],
                  ),
                ),
              if (fetalLaborFlags.isNotEmpty)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: ClinicalTheme.p1Amber.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: ClinicalTheme.p1Amber.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Icon(
                        Icons.child_friendly_rounded,
                        color: ClinicalTheme.p1Amber,
                        size: 18,
                      ),
                      const Text(
                        'Fetal & Labor Flags:',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: ClinicalTheme.p1Amber,
                        ),
                      ),
                      ...fetalLaborFlags.map((flag) {
                        final label =
                            flag.laborStageInference == LaborStageInference.activeLabor
                                ? '${flag.patientId} • ACTIVE LABOR (${(flag.avgContractionIntervalSec / 60).toStringAsFixed(1)}m)'
                                : '${flag.patientId} • REDUCED KICKS (${flag.kicksPerHour.toStringAsFixed(1)}/hr)';
                        return ActionChip(
                          label: Text(
                            label,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onPressed: () {
                            ref.read(selectedPatientIdProvider.notifier).state =
                                flag.patientId;
                            ref.read(activeNavigationIndexProvider.notifier).state = 2;
                          },
                        );
                      }),
                    ],
                  ),
                ),
              Expanded(
                child: filteredAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(
                    child: Text(
                      'Unable to load triage feed: $err',
                      style: const TextStyle(color: ClinicalTheme.p0Red),
                    ),
                  ),
                  data: (alerts) {
                    if (alerts.isEmpty) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              size: 56,
                              color: ClinicalTheme.primaryTeal,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'No alerts match the current triage filter',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: ClinicalTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: alerts.length,
                      itemBuilder: (context, index) {
                        final item = alerts[index];
                        return TriageAlertCard(
                          item: item,
                          doctors: doctors,
                          onInspectPatient: () {
                            ref.read(selectedPatientIdProvider.notifier).state =
                                item.patientId;
                            ref.read(activeNavigationIndexProvider.notifier).state = 2;
                          },
                          onAcknowledge: () {
                            ref.read(triageAlertsProvider.notifier).acknowledge(item.alertId);
                          },
                          onAssignDoctor: (doc) {
                            ref.read(triageAlertsProvider.notifier).assignDoctor(
                                  alertId: item.alertId,
                                  doctor: doc,
                                );
                          },
                          onNotifyDevices: () async {
                            final result = await ref
                                .read(triageAlertsProvider.notifier)
                                .notifyMotherAndAsha(item);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    result.success
                                        ? '${result.simulated ? '[Simulated FCM] ' : ''}Notified ${result.targetLabel}'
                                        : 'FCM dispatch failed: ${result.error}',
                                  ),
                                ),
                              );
                            }
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        if (MediaQuery.sizeOf(context).width >= 1080) const PhcStatsPanel(),
      ],
    );
  }
}

class _TriageFilterBar extends StatelessWidget {
  final RiskSeverity? selectedSeverity;
  final bool showAcknowledged;
  final ValueChanged<RiskSeverity?> onSelectSeverity;
  final ValueChanged<bool> onToggleShowAck;
  final VoidCallback onRefresh;
  final VoidCallback onSimulateP0;

  const _TriageFilterBar({
    required this.selectedSeverity,
    required this.showAcknowledged,
    required this.onSelectSeverity,
    required this.onToggleShowAck,
    required this.onRefresh,
    required this.onSimulateP0,
  });

  @override
  Widget build(BuildContext context) {
    final tiers = <(RiskSeverity?, String, Color)>[
      (null, 'All Alerts', ClinicalTheme.primaryTeal),
      (RiskSeverity.critical, 'P0 Critical', ClinicalTheme.p0Red),
      (RiskSeverity.high, 'P1 High', ClinicalTheme.p1Amber),
      (RiskSeverity.moderate, 'P2 Moderate', ClinicalTheme.p2Yellow),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: ClinicalTheme.bgSurface,
        border: Border(
          bottom: BorderSide(color: ClinicalTheme.borderSubtle),
        ),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ...tiers.map((tier) {
            final isSelected = selectedSeverity == tier.$1;
            return ChoiceChip(
              label: Text(
                tier.$2,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.black : tier.$3,
                ),
              ),
              selected: isSelected,
              selectedColor: tier.$3,
              backgroundColor: tier.$3.withValues(alpha: 0.1),
              side: BorderSide(color: tier.$3.withValues(alpha: 0.35)),
              onSelected: (_) => onSelectSeverity(tier.$1),
            );
          }),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Show Acknowledged'),
            selected: showAcknowledged,
            onSelected: onToggleShowAck,
          ),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            onPressed: onSimulateP0,
            icon: const Icon(Icons.notifications_active_outlined, size: 16),
            label: const Text('Simulate P0 SOS'),
          ),
          IconButton(
            tooltip: 'Sync Live Feed',
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
    );
  }
}
