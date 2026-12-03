import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/clinical_theme.dart';

class SubjectivePreeclampsiaCard extends StatelessWidget {
  final List<SubjectiveCheckin> checkins;

  const SubjectivePreeclampsiaCard({super.key, required this.checkins});

  @override
  Widget build(BuildContext context) {
    final latest = checkins.isNotEmpty ? checkins.first : null;
    final sevColor = latest != null
        ? ClinicalTheme.severityColor(latest.severity)
        : ClinicalTheme.primaryTeal;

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
          Row(
            children: [
              Icon(Icons.visibility_rounded, color: sevColor, size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Subjective Preeclampsia & Neuro-Visual Check-ins',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: ClinicalTheme.textPrimary,
                  ),
                ),
              ),
              if (latest != null)
                Text(
                  DateFormat('MMM d, HH:mm').format(latest.recordedAt.toLocal()),
                  style: const TextStyle(fontSize: 11, color: ClinicalTheme.textMuted),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (latest == null)
            const Text(
              'No subjective preeclampsia symptom check-ins reported for this mother.',
              style: TextStyle(color: ClinicalTheme.textMuted, fontSize: 13),
            )
          else ...[
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _SymptomTile(
                  label: 'Est. Visual BP',
                  value: '${latest.estimatedSystolic}/${latest.estimatedDiastolic} mmHg',
                  flagged: latest.estimatedSystolic >= 140,
                ),
                _SymptomTile(
                  label: 'Scotoma',
                  value: latest.hasScotoma
                      ? 'Present (${latest.scotomaCount} spots)'
                      : 'Absent',
                  flagged: latest.hasScotoma,
                ),
                _SymptomTile(
                  label: 'Diplopia / Photopsia',
                  value: latest.diplopiaPresent
                      ? 'Diplopia + ${(latest.photopsiaIntensity * 100).round()}%'
                      : 'Photopsia ${(latest.photopsiaIntensity * 100).round()}%',
                  flagged: latest.diplopiaPresent || latest.photopsiaIntensity >= 0.4,
                ),
                _SymptomTile(
                  label: 'Headache Locus',
                  value: latest.headacheLocation,
                  flagged: latest.headacheLocation != 'none',
                ),
                _SymptomTile(
                  label: 'Pitting Edema',
                  value: latest.pittingEdemaDepth,
                  flagged: latest.pittingEdemaDepth == 'moderate4mm' ||
                      latest.pittingEdemaDepth == 'severe8mm',
                ),
                _SymptomTile(
                  label: 'Intuition / Air Hunger',
                  value:
                      'Wrongness ${latest.wrongnessScore}/10 • Air ${latest.airHungerScore}/10',
                  flagged: latest.wrongnessScore >= 7 || latest.airHungerScore >= 6,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SymptomTile extends StatelessWidget {
  final String label;
  final String value;
  final bool flagged;

  const _SymptomTile({
    required this.label,
    required this.value,
    required this.flagged,
  });

  @override
  Widget build(BuildContext context) {
    final color = flagged ? ClinicalTheme.p0Red : ClinicalTheme.primaryTeal;
    return Container(
      width: 210,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10.5, color: ClinicalTheme.textSecondary),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: flagged ? const Color(0xFFFFB4BA) : ClinicalTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
