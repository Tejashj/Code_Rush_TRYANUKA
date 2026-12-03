import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/clinical_theme.dart';
import '../../digital_twin_inspector/providers/digital_twin_providers.dart';
import '../../inspector/providers/inspector_providers.dart';
import '../models/sbar_triage_brief.dart';
import '../providers/sbar_providers.dart';

class SbarTriageBriefCard extends ConsumerWidget {
  final PatientClinicalBundle bundle;
  final DigitalTwinPatientData twinData;

  const SbarTriageBriefCard({
    super.key,
    required this.bundle,
    required this.twinData,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patientId = bundle.summary.profile.id;
    final briefMap = ref.watch(sbarBriefMapProvider);
    final briefAsync = briefMap[patientId];
    final notifier = ref.read(sbarBriefMapProvider.notifier);

    // Build an immediate preview using deterministic rules if not yet generated.
    final fallbackPreview = ref
        .read(sbarTriageBriefServiceProvider)
        .buildRuleBasedBrief(
          bundle: bundle,
          forecast: twinData.forecast,
          hrAnomalies: twinData.hrAnomalies,
          voiceLogs: twinData.voiceLogs,
        );

    final activeBrief = briefAsync?.valueOrNull ?? fallbackPreview;
    final isLoading = briefAsync?.isLoading ?? false;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: activeBrief.dispatchedToAsha
              ? ClinicalTheme.safeGreen.withValues(alpha: 0.5)
              : ClinicalTheme.primaryTeal.withValues(alpha: 0.45),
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
                  const Icon(
                    Icons.assignment_turned_in_rounded,
                    color: ClinicalTheme.primaryTeal,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  const Flexible(
                    child: Text(
                      'Guardrailed SBAR Clinical Triage Brief',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ClinicalTheme.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: ClinicalTheme.bgElevated,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: ClinicalTheme.borderSubtle),
                    ),
                    child: Text(
                      activeBrief.sourceLabel,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: ClinicalTheme.accentBlue,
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
                    onPressed: isLoading
                        ? null
                        : () => notifier.generateOrRefresh(
                              bundle: bundle,
                              twinData: twinData,
                            ),
                    icon: isLoading
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome_rounded, size: 16),
                    label: const Text('Generate / Refresh SBAR Brief'),
                  ),
                  FilledButton.icon(
                    onPressed: isLoading
                        ? null
                        : () async {
                            await notifier.acknowledgeAndDispatchToAsha(
                              bundle: bundle,
                              brief: activeBrief,
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'SBAR order dispatched to ${bundle.summary.ashaWorkerName} via Supabase + Firebase.',
                                  ),
                                ),
                              );
                            }
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: activeBrief.dispatchedToAsha
                          ? ClinicalTheme.safeGreen
                          : ClinicalTheme.primaryTeal,
                      foregroundColor: Colors.black,
                    ),
                    icon: Icon(
                      activeBrief.dispatchedToAsha
                          ? Icons.verified_rounded
                          : Icons.send_rounded,
                      size: 16,
                    ),
                    label: Text(
                      activeBrief.dispatchedToAsha
                          ? 'Dispatched to ASHA'
                          : 'Acknowledge & Dispatch Action to ASHA',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          _SbarRow(
            letter: 'S',
            title: 'Situation',
            body: activeBrief.situation,
            color: ClinicalTheme.p0Red,
          ),
          _SbarRow(
            letter: 'B',
            title: 'Background',
            body: activeBrief.background,
            color: ClinicalTheme.accentBlue,
          ),
          _SbarRow(
            letter: 'A',
            title: 'Assessment',
            body: activeBrief.assessment,
            color: ClinicalTheme.p1Amber,
          ),
          _SbarRow(
            letter: 'R',
            title: 'Recommendation',
            body: activeBrief.recommendation,
            color: ClinicalTheme.primaryTeal,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                activeBrief.disclaimer,
                style: const TextStyle(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: ClinicalTheme.textMuted,
                ),
              ),
              if (activeBrief.dispatchedAt != null)
                Text(
                  'Dispatched at ${DateFormat('HH:mm:ss').format(activeBrief.dispatchedAt!.toLocal())}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: ClinicalTheme.safeGreen,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SbarRow extends StatelessWidget {
  final String letter;
  final String title;
  final String body;
  final Color color;

  const _SbarRow({
    required this.letter,
    required this.title,
    required this.body,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: color.withValues(alpha: 0.45)),
            ),
            child: Text(
              letter,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 13,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: ClinicalTheme.textPrimary,
                ),
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: TextStyle(fontWeight: FontWeight.w700, color: color),
                  ),
                  TextSpan(
                    text: body,
                    style: const TextStyle(color: ClinicalTheme.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
