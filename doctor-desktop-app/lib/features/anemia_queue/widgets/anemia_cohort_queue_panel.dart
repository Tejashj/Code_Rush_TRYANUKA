import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/service_providers.dart';
import '../../../core/theme/clinical_theme.dart';
import '../providers/anemia_providers.dart';
import 'anemia_referral_card.dart';

/// Filterable Anemia & Iron-Sucrose Referral Queue panel.
/// When [patientScoped] is true, displays screenings for the active patient in
/// `PatientInspectorView`; otherwise renders the full Chiguru PHC queue.
class AnemiaCohortQueuePanel extends ConsumerWidget {
  final bool patientScoped;

  const AnemiaCohortQueuePanel({
    super.key,
    this.patientScoped = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (patientScoped) {
      final items = ref.watch(selectedPatientAnemiaProvider);
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: ClinicalTheme.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ClinicalTheme.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.bloodtype_rounded, color: ClinicalTheme.p0Red, size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Anemia Screening & Iron-Sucrose Referral Status',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: ClinicalTheme.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              const Text(
                'No conjunctiva or nailbed anemia screenings recorded for this mother.',
                style: TextStyle(color: ClinicalTheme.textMuted, fontSize: 13),
              )
            else
              ...items.map(
                (item) => AnemiaReferralCard(
                  item: item,
                  showInspectButton: false,
                  onApproveIronSucrose: () => ref
                      .read(anemiaQueueProvider.notifier)
                      .approveIronSucroseSlot(item.screening.id),
                  onDispatchAsha: () => ref
                      .read(anemiaQueueProvider.notifier)
                      .dispatchAshaFollowUp(item.screening.id),
                ),
              ),
          ],
        ),
      );
    }

    final filteredAsync = ref.watch(filteredAnemiaQueueProvider);
    final selectedTier = ref.watch(anemiaTierFilterProvider);
    final onlyReferral = ref.watch(anemiaOnlyReferralProvider);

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
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ...[
                (null, 'All Screenings', ClinicalTheme.primaryTeal),
                (AnemiaTier.severe, 'Severe (<7.0)', ClinicalTheme.p0Red),
                (AnemiaTier.moderate, 'Moderate (7.0–9.9)', ClinicalTheme.p1Amber),
                (AnemiaTier.mild, 'Mild (10.0–10.9)', ClinicalTheme.p2Yellow),
                (AnemiaTier.normal, 'Normal', ClinicalTheme.safeGreen),
              ].map((entry) {
                final isSelected = selectedTier == entry.$1;
                return ChoiceChip(
                  label: Text(
                    entry.$2,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.black : entry.$3,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: entry.$3,
                  backgroundColor: entry.$3.withValues(alpha: 0.1),
                  side: BorderSide(color: entry.$3.withValues(alpha: 0.35)),
                  onSelected: (_) =>
                      ref.read(anemiaTierFilterProvider.notifier).state = entry.$1,
                );
              }),
              FilterChip(
                label: const Text('Needs Iron-Sucrose Referral'),
                selected: onlyReferral,
                onSelected: (v) =>
                    ref.read(anemiaOnlyReferralProvider.notifier).state = v,
              ),
              IconButton(
                tooltip: 'Refresh Anemia Queue',
                onPressed: () => ref.read(anemiaQueueProvider.notifier).refresh(),
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
        ),
        Expanded(
          child: filteredAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error loading anemia queue: $e')),
            data: (items) {
              if (items.isEmpty) {
                return const Center(
                  child: Text(
                    'No anemia screenings match the current filter.',
                    style: TextStyle(color: ClinicalTheme.textSecondary),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return AnemiaReferralCard(
                    item: item,
                    onInspectPatient: () {
                      ref.read(selectedPatientIdProvider.notifier).state =
                          item.screening.patientId;
                      ref.read(activeNavigationIndexProvider.notifier).state = 2;
                    },
                    onApproveIronSucrose: () async {
                      await ref
                          .read(anemiaQueueProvider.notifier)
                          .approveIronSucroseSlot(item.screening.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Approved IV Iron Sucrose / Blood-Bank slot for ${item.patientName}',
                            ),
                          ),
                        );
                      }
                    },
                    onDispatchAsha: () async {
                      await ref
                          .read(anemiaQueueProvider.notifier)
                          .dispatchAshaFollowUp(item.screening.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Dispatched ASHA follow-up to ${item.ashaWorkerName}',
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
    );
  }
}
