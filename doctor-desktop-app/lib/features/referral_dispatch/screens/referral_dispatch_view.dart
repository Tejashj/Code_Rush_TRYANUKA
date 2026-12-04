import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/service_providers.dart';
import '../../../core/theme/clinical_theme.dart';
import '../providers/referral_dispatch_providers.dart';

class ReferralDispatchView extends ConsumerWidget {
  const ReferralDispatchView({super.key});

  Color _hazardColor(MonsoonHazardLevel h) => switch (h) {
        MonsoonHazardLevel.clear => ClinicalTheme.safeGreen,
        MonsoonHazardLevel.heavyRainSlip => ClinicalTheme.p1Amber,
        MonsoonHazardLevel.landslideDetour => ClinicalTheme.p1Amber,
        MonsoonHazardLevel.bridgeSubmerged => ClinicalTheme.p0Red,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facilitiesAsync = ref.watch(facilityReadinessProvider);
    final dispatchesAsync = ref.watch(referralDispatchProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_hospital_rounded,
                  color: ClinicalTheme.primaryTeal, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Chiguru PHC / CHC-FRU / Tertiary Bed, NICU, O-Neg Blood & MgSO4 Readiness Matrix',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: ClinicalTheme.textPrimary,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Refresh Facility Capacity',
                onPressed: () {
                  ref.invalidate(facilityReadinessProvider);
                  ref.read(referralDispatchProvider.notifier).refresh();
                },
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: 10),
          facilitiesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error loading facility readiness: $e'),
            data: (facilities) => Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: ClinicalTheme.bgCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ClinicalTheme.borderSubtle),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 22,
                  columns: const [
                    DataColumn(label: Text('FACILITY')),
                    DataColumn(label: Text('TALUK')),
                    DataColumn(label: Text('TIER')),
                    DataColumn(label: Text('DELIVERY BEDS')),
                    DataColumn(label: Text('NICU WARMERS')),
                    DataColumn(label: Text('O-NEG BLOOD')),
                    DataColumn(label: Text('MgSO4 VIALS')),
                  ],
                  rows: facilities.map((f) {
                    return DataRow(
                      cells: [
                        DataCell(
                          Text(
                            f.facilityName,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        DataCell(Text(f.taluk)),
                        DataCell(Text(f.facilityTier.displayLabel)),
                        DataCell(
                          Text(
                            '${f.availableDeliveryBeds} free',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: f.availableDeliveryBeds > 0
                                  ? ClinicalTheme.safeGreen
                                  : ClinicalTheme.p0Red,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            '${f.availableNicuWarmers} free',
                            style: TextStyle(
                              color: f.availableNicuWarmers > 0
                                  ? ClinicalTheme.accentBlue
                                  : ClinicalTheme.textMuted,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            f.bloodBankActive
                                ? '${f.oNegativeUnits} units (Active)'
                                : 'No Blood Bank',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: f.bloodBankActive && f.oNegativeUnits > 0
                                  ? ClinicalTheme.primaryTeal
                                  : ClinicalTheme.p1Amber,
                            ),
                          ),
                        ),
                        DataCell(Text('${f.mgso4VialsReady} vials')),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Row(
            children: [
              Icon(Icons.emergency_share_rounded, color: ClinicalTheme.p0Red, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Chiguru Monsoon & Terrain-Aware 108 / PHC Ambulance Referral Queue',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: ClinicalTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          dispatchesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error computing referral routes: $e'),
            data: (items) => Column(
              children: items.map((item) {
                final plan = item.plan;
                final sevColor = ClinicalTheme.severityColor(item.patient.riskSeverity);
                final hazardColor = _hazardColor(plan.monsoonHazardLevel);
                final isDispatched =
                    plan.status != AmbulanceDispatchStatus.recommended;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: ClinicalTheme.bgCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDispatched
                          ? ClinicalTheme.safeGreen.withValues(alpha: 0.5)
                          : sevColor.withValues(alpha: 0.4),
                    ),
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
                              color: sevColor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Text(
                              item.patient.riskSeverity.priorityTier,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                                color: sevColor,
                              ),
                            ),
                          ),
                          Text(
                            '${item.patient.profile.fullName} (W${item.patient.gestationalWeek})',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: ClinicalTheme.textPrimary,
                            ),
                          ),
                          Text(
                            '${plan.originVillage} → ${plan.targetFacilityName}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: ClinicalTheme.accentBlue,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: hazardColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: hazardColor.withValues(alpha: 0.4)),
                            ),
                            child: Text(
                              '${plan.monsoonHazardLevel.displayLabel} • ETA ${plan.estimatedEtaMinutes}m',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: hazardColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${plan.ambulanceAssigned} • ${plan.routeNotes}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: ClinicalTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () {
                              ref.read(selectedPatientIdProvider.notifier).state =
                                  item.patient.profile.id;
                              ref
                                  .read(activeNavigationIndexProvider.notifier)
                                  .state = 2;
                            },
                            icon: const Icon(Icons.person_search_rounded, size: 16),
                            label: const Text('Inspect Patient'),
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
                                            'Dispatched ${plan.ambulanceAssigned} to ${plan.targetFacilityName} (${plan.estimatedEtaMinutes}m ETA).',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                            style: FilledButton.styleFrom(
                              backgroundColor: isDispatched
                                  ? ClinicalTheme.safeGreen
                                  : (item.patient.riskSeverity ==
                                          RiskSeverity.critical
                                      ? ClinicalTheme.p0Red
                                      : ClinicalTheme.primaryTeal),
                              foregroundColor: isDispatched ||
                                      item.patient.riskSeverity !=
                                          RiskSeverity.critical
                                  ? Colors.black
                                  : Colors.white,
                            ),
                            icon: Icon(
                              isDispatched
                                  ? Icons.verified_rounded
                                  : Icons.local_shipping_rounded,
                              size: 16,
                            ),
                            label: Text(
                              isDispatched
                                  ? 'Ambulance Dispatched & Bed Reserved'
                                  : 'Dispatch 108 / PHC Ambulance & Reserve Bed',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
