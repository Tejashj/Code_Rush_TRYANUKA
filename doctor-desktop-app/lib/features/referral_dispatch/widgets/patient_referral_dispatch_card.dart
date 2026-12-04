import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/clinical_theme.dart';
import '../providers/referral_dispatch_providers.dart';
import 'referral_handover_dialog.dart';

class PatientReferralDispatchCard extends ConsumerWidget {
  const PatientReferralDispatchCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(selectedPatientDispatchItemProvider);
    if (item == null) {
      return const SizedBox.shrink();
    }

    final plan = item.plan;
    final isDispatched = plan.status != AmbulanceDispatchStatus.recommended;
    final hazardColor = plan.monsoonHazardLevel == MonsoonHazardLevel.clear
        ? ClinicalTheme.safeGreen
        : (plan.monsoonHazardLevel == MonsoonHazardLevel.bridgeSubmerged
            ? ClinicalTheme.p0Red
            : ClinicalTheme.p1Amber);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDispatched
              ? ClinicalTheme.safeGreen.withValues(alpha: 0.5)
              : hazardColor.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.local_shipping_rounded, color: hazardColor, size: 19),
                  const SizedBox(width: 8),
                  const Flexible(
                    child: Text(
                      'Chiguru Monsoon & Terrain Ambulance Dispatch',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ClinicalTheme.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => showReferralHandoverSlipDialog(
                      context: context,
                      ref: ref,
                    ),
                    icon: const Icon(Icons.description_outlined, size: 16),
                    label: const Text('Generate Official RCH Referral Handover Slip'),
                  ),
                  FilledButton.icon(
                    onPressed: isDispatched
                        ? null
                        : () async {
                            await ref
                                .read(referralDispatchProvider.notifier)
                                .dispatchAmbulance(item);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Dispatched ${plan.ambulanceAssigned} to ${plan.targetFacilityName}.',
                                  ),
                                ),
                              );
                            }
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: isDispatched
                          ? ClinicalTheme.safeGreen
                          : ClinicalTheme.primaryTeal,
                      foregroundColor: Colors.black,
                    ),
                    icon: Icon(
                      isDispatched
                          ? Icons.verified_rounded
                          : Icons.local_shipping_rounded,
                      size: 16,
                    ),
                    label: Text(
                      isDispatched
                          ? 'Ambulance Dispatched (${plan.estimatedEtaMinutes}m ETA)'
                          : 'Dispatch 108 / PHC Ambulance & Reserve Bed',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Target: ${plan.targetFacilityName} (${plan.facilityTier.displayLabel}) • '
            'Unit: ${plan.ambulanceAssigned} • Adjusted ETA: ${plan.estimatedEtaMinutes} mins',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: ClinicalTheme.accentBlue,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${plan.monsoonHazardLevel.displayLabel}: ${plan.routeNotes}',
            style: const TextStyle(fontSize: 12, color: ClinicalTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}
