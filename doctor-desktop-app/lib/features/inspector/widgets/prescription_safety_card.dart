import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/clinical_theme.dart';

class PrescriptionSafetyCard extends StatelessWidget {
  final List<PrescriptionAlert> prescriptions;

  const PrescriptionSafetyCard({super.key, required this.prescriptions});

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
              Icon(Icons.medication_liquid_rounded, color: ClinicalTheme.p1Amber, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Prescription Safety Flags (OCR + Pregnancy Guardrails)',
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
          if (prescriptions.isEmpty)
            const Text(
              'No scanned prescriptions or medication flags recorded.',
              style: TextStyle(color: ClinicalTheme.textMuted, fontSize: 13),
            )
          else
            ...prescriptions.map((rx) {
              final sevColor = ClinicalTheme.severityColor(rx.severity);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ClinicalTheme.bgElevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: sevColor.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: sevColor.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            rx.severity.displayLabel,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: sevColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            rx.extractedText,
                            style: const TextStyle(
                              fontSize: 12,
                              color: ClinicalTheme.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          DateFormat('MMM d, HH:mm').format(rx.analyzedAt.toLocal()),
                          style: const TextStyle(
                            fontSize: 11,
                            color: ClinicalTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...rx.medications.map((med) {
                      final isWarning = med.pregnancySafety.toUpperCase().contains('AVOID') ||
                          med.pregnancySafety.toUpperCase().contains('CONTRAINDICATED');
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              isWarning
                                  ? Icons.dangerous_rounded
                                  : Icons.check_circle_outline_rounded,
                              size: 16,
                              color: isWarning
                                  ? ClinicalTheme.p0Red
                                  : ClinicalTheme.safeGreen,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: ClinicalTheme.textPrimary,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: '${med.name}: ',
                                      style: const TextStyle(fontWeight: FontWeight.w700),
                                    ),
                                    TextSpan(
                                      text: med.pregnancySafety,
                                      style: TextStyle(
                                        color: isWarning
                                            ? const Color(0xFFFFB4BA)
                                            : ClinicalTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    if (rx.generalAdvice.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Clinical Note: ${rx.generalAdvice}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: ClinicalTheme.textSecondary,
                        ),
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
