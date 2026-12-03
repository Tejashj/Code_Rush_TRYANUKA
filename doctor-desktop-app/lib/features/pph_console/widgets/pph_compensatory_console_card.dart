import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/clinical_theme.dart';
import '../../inspector/providers/inspector_providers.dart';
import '../providers/pph_providers.dart';

class PphCompensatoryConsoleCard extends ConsumerWidget {
  final PatientClinicalBundle bundle;

  const PphCompensatoryConsoleCard({super.key, required this.bundle});

  Color _tierColor(PphRiskTier tier) => switch (tier) {
        PphRiskTier.criticalPph => ClinicalTheme.p0Red,
        PphRiskTier.preCrashWarning => ClinicalTheme.p0Red,
        PphRiskTier.earlyVasoconstriction => ClinicalTheme.p1Amber,
        PphRiskTier.stable => ClinicalTheme.safeGreen,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pphAsync = ref.watch(selectedPatientPphProvider);
    final mobilizedIds = ref.watch(mobilizedPphProtocolIdsProvider);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ClinicalTheme.borderSubtle),
      ),
      child: pphAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('Error loading PPH console: $e'),
        data: (assessments) {
          if (assessments.isEmpty) {
            return const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.emergency_outlined, color: ClinicalTheme.p0Red, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'PPH Compensatory Reserve Early-Warning Console',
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
                  'No postnatal PPH compensatory reserve telemetry recorded for this mother.',
                  style: TextStyle(color: ClinicalTheme.textMuted, fontSize: 13),
                ),
              ],
            );
          }

          final a = assessments.first;
          final color = _tierColor(a.riskTier);
          final isMobilized = mobilizedIds.contains(a.id);
          final isOccult = a.systolicBp >= 100 && a.shockIndex >= 1.0;

          return Column(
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
                      Icon(Icons.health_and_safety_rounded, color: color, size: 19),
                      const SizedBox(width: 8),
                      const Flexible(
                        child: Text(
                          'PPH Compensatory Reserve Early-Warning Console',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: ClinicalTheme.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: color.withValues(alpha: 0.45)),
                        ),
                        child: Text(
                          a.riskTier.displayLabel.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  FilledButton.icon(
                    onPressed: isMobilized
                        ? null
                        : () async {
                            await ref
                                .read(pphProtocolDispatcherProvider)
                                .mobilizeBloodBankAndOxytocin(
                                  assessment: a,
                                  patientName: bundle.summary.profile.fullName,
                                  phcCenter: bundle.summary.phcCenter,
                                  ashaWorkerName: bundle.summary.ashaWorkerName,
                                  fcmToken: bundle.summary.profile.fcmToken,
                                );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Blood Bank (O-Neg / Crossmatch) & Oxytocin protocol mobilized for ${bundle.summary.profile.fullName}.',
                                  ),
                                ),
                              );
                            }
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: isMobilized
                          ? ClinicalTheme.safeGreen
                          : (a.riskTier.isUrgent
                              ? ClinicalTheme.p0Red
                              : ClinicalTheme.primaryTeal),
                      foregroundColor: isMobilized || !a.riskTier.isUrgent
                          ? Colors.black
                          : Colors.white,
                    ),
                    icon: Icon(
                      isMobilized ? Icons.verified_rounded : Icons.bloodtype_rounded,
                      size: 16,
                    ),
                    label: Text(
                      isMobilized
                          ? 'Blood Bank & Oxytocin Mobilized'
                          : 'Mobilize Blood Bank (O-Neg / Crossmatch) & Oxytocin Protocol',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              if (isOccult) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: ClinicalTheme.p0Red.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: ClinicalTheme.p0Red.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: ClinicalTheme.p0Red, size: 17),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'OCCULT PPH PRE-CRASH WARNING: Systolic BP (${a.systolicBp.round()} mmHg) appears compensated, '
                          'but Shock Index (${a.shockIndex.toStringAsFixed(2)}) & Compensatory Reserve (${a.compensatoryReserveScore.round()}/100) '
                          'indicate ~${a.estimatedMinutesToDecompensation} min lead time before hypotension.',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFFFD6D9),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              // Compensatory Reserve Gauge (0-100)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: ClinicalTheme.bgElevated,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Compensatory Reserve Index (CRI)',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: ClinicalTheme.textPrimary,
                          ),
                        ),
                        Text(
                          '${a.compensatoryReserveScore.toStringAsFixed(0)} / 100',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (a.compensatoryReserveScore / 100.0).clamp(0.0, 1.0),
                        minHeight: 10,
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Assessed ${DateFormat('MMM d, HH:mm').format(a.assessedAt.toLocal())} • '
                      'HR ${a.heartRateBpm.round()} bpm • SBP ${a.systolicBp.round()} mmHg',
                      style: const TextStyle(fontSize: 11, color: ClinicalTheme.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _PphMetricTile(
                    label: 'Shock Index (HR/SBP)',
                    value: a.shockIndex.toStringAsFixed(2),
                    color: a.shockIndex >= 1.0
                        ? ClinicalTheme.p0Red
                        : ClinicalTheme.primaryTeal,
                  ),
                  _PphMetricTile(
                    label: 'PPG Perfusion Index',
                    value: '${a.ppgPerfusionIndex.toStringAsFixed(2)}%',
                    color: a.ppgPerfusionIndex < 0.7
                        ? ClinicalTheme.p1Amber
                        : ClinicalTheme.accentBlue,
                  ),
                  _PphMetricTile(
                    label: 'Dicrotic Notch',
                    value: a.dicroticNotchPresent ? 'Present' : 'LOST (Vasoconstricted)',
                    color: a.dicroticNotchPresent
                        ? ClinicalTheme.safeGreen
                        : ClinicalTheme.p0Red,
                  ),
                  _PphMetricTile(
                    label: 'Est. Lead Time',
                    value: '~${a.estimatedMinutesToDecompensation} mins',
                    color: a.estimatedMinutesToDecompensation <= 45
                        ? ClinicalTheme.p0Red
                        : ClinicalTheme.textSecondary,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PphMetricTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _PphMetricTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 185,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10.5, color: ClinicalTheme.textSecondary)),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }
}
