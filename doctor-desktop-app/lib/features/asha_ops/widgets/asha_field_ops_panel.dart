import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/service_providers.dart';
import '../../../core/theme/clinical_theme.dart';
import '../providers/asha_ops_providers.dart';

class AshaFieldOpsPanel extends ConsumerWidget {
  const AshaFieldOpsPanel({super.key});

  Color _transportColor(AshaSyncTransport t) => switch (t) {
        AshaSyncTransport.supabaseDirect => ClinicalTheme.safeGreen,
        AshaSyncTransport.medmeshBleHop => ClinicalTheme.accentBlue,
        AshaSyncTransport.offlineQueueReplay => ClinicalTheme.p1Amber,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visitsAsync = ref.watch(ashaFieldVisitsProvider);

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: const BoxDecoration(
            color: ClinicalTheme.bgSurface,
            border: Border(bottom: BorderSide(color: ClinicalTheme.borderSubtle)),
          ),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Live ASHA Household Visits & Delay-Tolerant Sync Telemetry',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: ClinicalTheme.textPrimary,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton.icon(
                    onPressed: () => _openPriorityTaskDialog(context, ref),
                    icon: const Icon(Icons.add_task_rounded, size: 16),
                    label: const Text('Send Priority Home-Visit Task to ASHA'),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Refresh ASHA Feed',
                    onPressed: () =>
                        ref.read(ashaFieldVisitsProvider.notifier).refresh(),
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: visitsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error loading ASHA visits: $e')),
            data: (visits) => ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: visits.length,
              itemBuilder: (context, index) {
                final v = visits[index];
                final tColor = _transportColor(v.syncTransport);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: ClinicalTheme.bgCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: ClinicalTheme.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: tColor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(
                                  color: tColor.withValues(alpha: 0.45)),
                            ),
                            child: Text(
                              v.syncTransport.displayLabel,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: tColor,
                              ),
                            ),
                          ),
                          Text(
                            v.ashaWorkerName,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: ClinicalTheme.textPrimary,
                            ),
                          ),
                          Text(
                            '→ ${v.patientName} (${v.village})',
                            style: const TextStyle(
                              fontSize: 13,
                              color: ClinicalTheme.textSecondary,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: (v.doctorInstructionAcked
                                      ? ClinicalTheme.safeGreen
                                      : ClinicalTheme.p1Amber)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              v.doctorInstructionAcked
                                  ? 'Doctor Orders Acked'
                                  : 'Pending ASHA Ack',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: v.doctorInstructionAcked
                                    ? ClinicalTheme.safeGreen
                                    : ClinicalTheme.p1Amber,
                              ),
                            ),
                          ),
                          Text(
                            DateFormat('MMM d, HH:mm')
                                .format(v.visitedAt.toLocal()),
                            style: const TextStyle(
                              fontSize: 11,
                              color: ClinicalTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                      if (v.notes.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          v.notes,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: ClinicalTheme.textSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          ...v.completedScreenings.map(
                            (s) => Chip(
                              label: Text(
                                s,
                                style: const TextStyle(fontSize: 11.5),
                              ),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              ref.read(selectedPatientIdProvider.notifier).state =
                                  v.patientId;
                              ref
                                  .read(activeNavigationIndexProvider.notifier)
                                  .state = 2;
                            },
                            icon: const Icon(Icons.person_search_rounded, size: 15),
                            label: const Text('Inspect Mother'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openPriorityTaskDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final controller = TextEditingController(
      text: 'Repeat BP, check pedal edema, and verify Iron Sucrose / MNT adherence.',
    );
    final visits = ref.read(ashaFieldVisitsProvider).valueOrNull ?? const [];
    final first = visits.isNotEmpty ? visits.first : null;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Send Priority Home-Visit Task to ASHA'),
        content: SizedBox(
          width: 440,
          child: TextField(
            controller: controller,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Home-Visit Clinical Instructions',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Dispatch Task'),
          ),
        ],
      ),
    );

    if (confirmed == true && controller.text.trim().isNotEmpty && first != null) {
      await ref.read(ashaFieldVisitsProvider.notifier).sendPriorityHomeVisitTask(
            ashaWorkerId: first.ashaWorkerId,
            ashaWorkerName: first.ashaWorkerName,
            patientId: first.patientId,
            patientName: first.patientName,
            village: first.village,
            phcCenter: 'Thirthahalli PHC',
            taskInstructions: controller.text.trim(),
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Priority home-visit task dispatched to ${first.ashaWorkerName}.',
            ),
          ),
        );
      }
    }
    controller.dispose();
  }
}
