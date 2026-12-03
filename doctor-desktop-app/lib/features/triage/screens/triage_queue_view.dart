import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/service_providers.dart';
import '../../../core/theme/clinical_theme.dart';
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
