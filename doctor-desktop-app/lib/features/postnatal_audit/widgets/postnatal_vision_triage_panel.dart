import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/clinical_theme.dart';
import '../../inspector/providers/inspector_providers.dart';
import '../providers/postnatal_audit_providers.dart';

class PostnatalVisionTriagePanel extends ConsumerWidget {
  final PatientClinicalBundle bundle;

  const PostnatalVisionTriagePanel({super.key, required this.bundle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visionAsync = ref.watch(selectedPatientPostnatalVisionProvider);
    final nicuReservedIds = ref.watch(nicuReservedIdsProvider);
    final woundOrderedIds = ref.watch(woundReviewOrderedIdsProvider);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ClinicalTheme.borderSubtle),
      ),
      child: visionAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('Error loading postnatal screenings: $e'),
        data: (screenings) {
          final jaundiceList = screenings
              .where((s) => s.screeningType == PostnatalScreeningType.neonatalJaundice)
              .toList();
          final woundList = screenings
              .where((s) => s.screeningType == PostnatalScreeningType.csectionIncision)
              .toList();

          if (jaundiceList.isEmpty && woundList.isEmpty) {
            return const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.child_care_rounded, color: ClinicalTheme.p2Yellow, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Postnatal Neonatal Jaundice & C-Section Incision Triage',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ClinicalTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Text(
                  'No neonatal jaundice or C-section wound vision screenings recorded yet.',
                  style: TextStyle(color: ClinicalTheme.textMuted, fontSize: 13),
                ),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.child_care_rounded, color: ClinicalTheme.p2Yellow, size: 19),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Postnatal Neonatal Jaundice & C-Section Incision Triage',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ClinicalTheme.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final sideBySide = constraints.maxWidth >= 820;
                  final biliCard = _JaundiceCard(
                    screening: jaundiceList.isNotEmpty ? jaundiceList.first : null,
                    reserved: jaundiceList.isNotEmpty &&
                        nicuReservedIds.contains(jaundiceList.first.id),
                    onReserveNicu: jaundiceList.isEmpty
                        ? null
                        : () async {
                            await ref
                                .read(postnatalActionDispatcherProvider)
                                .reserveNicuPhototherapy(
                                  screening: jaundiceList.first,
                                  patientName: bundle.summary.profile.fullName,
                                  phcCenter: bundle.summary.phcCenter,
                                  ashaWorkerName: bundle.summary.ashaWorkerName,
                                  fcmToken: bundle.summary.profile.fcmToken,
                                );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'NICU Phototherapy Unit reserved & ASHA notified.',
                                  ),
                                ),
                              );
                            }
                          },
                  );
                  final woundCard = _WoundCard(
                    screening: woundList.isNotEmpty ? woundList.first : null,
                    ordered: woundList.isNotEmpty &&
                        woundOrderedIds.contains(woundList.first.id),
                    onPrescribeReview: woundList.isEmpty
                        ? null
                        : () async {
                            await ref
                                .read(postnatalActionDispatcherProvider)
                                .prescribeWoundReview(
                                  screening: woundList.first,
                                  patientName: bundle.summary.profile.fullName,
                                  phcCenter: bundle.summary.phcCenter,
                                  ashaWorkerName: bundle.summary.ashaWorkerName,
                                  fcmToken: bundle.summary.profile.fcmToken,
                                );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Targeted Wound Culture / Antibiotic Review dispatched.',
                                  ),
                                ),
                              );
                            }
                          },
                  );

                  if (sideBySide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: biliCard),
                        const SizedBox(width: 16),
                        Expanded(child: woundCard),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      biliCard,
                      const SizedBox(height: 12),
                      woundCard,
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _JaundiceCard extends StatelessWidget {
  final PostnatalVisionScreening? screening;
  final bool reserved;
  final VoidCallback? onReserveNicu;

  const _JaundiceCard({
    required this.screening,
    required this.reserved,
    required this.onReserveNicu,
  });

  @override
  Widget build(BuildContext context) {
    final s = screening;
    if (s == null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: ClinicalTheme.bgElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ClinicalTheme.borderSubtle),
        ),
        child: const Text(
          'No neonatal bilirubin screening recorded.',
          style: TextStyle(color: ClinicalTheme.textMuted),
        ),
      );
    }

    final bili = s.bilirubinMgDl ?? 0.0;
    final color = bili >= 15.0 || s.jaundiceZone == JaundiceZone.palmsSolesCritical
        ? ClinicalTheme.p0Red
        : (bili >= 10.0 ? ClinicalTheme.p1Amber : ClinicalTheme.safeGreen);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.wb_incandescent_rounded, color: color, size: 17),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Newborn Bilirubin & Kramer Zone',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: ClinicalTheme.textPrimary,
                  ),
                ),
              ),
              Text(
                '${bili.toStringAsFixed(1)} mg/dL',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Zone: ${s.jaundiceZone.displayLabel} • Confidence ${(s.confidenceScore * 100).round()}% • '
            '${DateFormat('MMM d, HH:mm').format(s.scannedAt.toLocal())}',
            style: const TextStyle(fontSize: 11.5, color: ClinicalTheme.textSecondary),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: reserved ? null : onReserveNicu,
            style: FilledButton.styleFrom(
              backgroundColor: reserved
                  ? ClinicalTheme.safeGreen
                  : (s.urgentReferralRequired ? ClinicalTheme.p0Red : ClinicalTheme.primaryTeal),
              foregroundColor:
                  reserved || !s.urgentReferralRequired ? Colors.black : Colors.white,
            ),
            icon: Icon(
              reserved ? Icons.verified_rounded : Icons.local_hospital_rounded,
              size: 16,
            ),
            label: Text(
              reserved
                  ? 'NICU Phototherapy Reserved'
                  : 'Reserve NICU Phototherapy Unit',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _WoundCard extends StatelessWidget {
  final PostnatalVisionScreening? screening;
  final bool ordered;
  final VoidCallback? onPrescribeReview;

  const _WoundCard({
    required this.screening,
    required this.ordered,
    required this.onPrescribeReview,
  });

  Color _woundColor(WoundStatus status) => switch (status) {
        WoundStatus.cleanHealing => ClinicalTheme.safeGreen,
        WoundStatus.mildErythema => ClinicalTheme.p1Amber,
        WoundStatus.purulentExudate => ClinicalTheme.p0Red,
        WoundStatus.dehiscenceRisk => ClinicalTheme.p0Red,
      };

  @override
  Widget build(BuildContext context) {
    final s = screening;
    if (s == null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: ClinicalTheme.bgElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ClinicalTheme.borderSubtle),
        ),
        child: const Text(
          'No C-section incision screening recorded.',
          style: TextStyle(color: ClinicalTheme.textMuted),
        ),
      );
    }

    final color = _woundColor(s.woundStatus);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.healing_rounded, color: color, size: 17),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Maternal C-Section Incision Healing',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: ClinicalTheme.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  s.woundStatus.displayLabel.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Confidence ${(s.confidenceScore * 100).round()}% • '
            '${DateFormat('MMM d, HH:mm').format(s.scannedAt.toLocal())}',
            style: const TextStyle(fontSize: 11.5, color: ClinicalTheme.textSecondary),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: ordered ? null : onPrescribeReview,
            icon: Icon(
              ordered ? Icons.verified_rounded : Icons.medication_rounded,
              size: 16,
            ),
            label: Text(
              ordered
                  ? 'Wound Culture / Antibiotic Ordered'
                  : 'Prescribe Targeted Wound Culture / Antibiotic Review',
            ),
          ),
        ],
      ),
    );
  }
}
