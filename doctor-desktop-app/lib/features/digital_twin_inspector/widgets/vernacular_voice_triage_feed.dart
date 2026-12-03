import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/clinical_theme.dart';

class VernacularVoiceTriageFeed extends StatelessWidget {
  final List<VoiceTriageResult> logs;

  const VernacularVoiceTriageFeed({super.key, required this.logs});

  @override
  Widget build(BuildContext context) {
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
              Icon(Icons.record_voice_over_rounded, color: ClinicalTheme.primaryTeal, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Vernacular Voice Triage Feed (Kannada / Hindi / English)',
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
          if (logs.isEmpty)
            const Text(
              'No voice triage transcripts logged for this mother yet.',
              style: TextStyle(color: ClinicalTheme.textMuted, fontSize: 13),
            )
          else
            ...logs.map((log) {
              final sevColor = ClinicalTheme.severityColor(log.urgencyLevel);
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ClinicalTheme.bgElevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: log.triggeredSos
                        ? ClinicalTheme.p0Red.withValues(alpha: 0.55)
                        : ClinicalTheme.borderSubtle,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _Badge(
                          text: log.detectedLanguage.toUpperCase(),
                          color: ClinicalTheme.accentBlue,
                        ),
                        _Badge(
                          text: log.urgencyLevel.displayLabel,
                          color: sevColor,
                        ),
                        if (log.triggeredSos)
                          const _Badge(
                            text: 'AUTO-SOS TRIGGERED',
                            color: ClinicalTheme.p0Red,
                          ),
                        Text(
                          DateFormat('MMM d, HH:mm').format(log.recordedAt.toLocal()),
                          style: const TextStyle(
                            fontSize: 11,
                            color: ClinicalTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '“${log.transcript}”',
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: ClinicalTheme.textPrimary,
                      ),
                    ),
                    if (log.extractedSymptoms.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: log.extractedSymptoms.entries
                            .map(
                              (e) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: sevColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: sevColor.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Text(
                                  '${e.key}: ${e.value}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: sevColor,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;

  const _Badge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}
