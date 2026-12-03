import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/clinical_theme.dart';
import '../models/anemia_referral_item.dart';

class AnemiaReferralCard extends StatelessWidget {
  final AnemiaReferralItem item;
  final bool showInspectButton;
  final VoidCallback? onInspectPatient;
  final VoidCallback onApproveIronSucrose;
  final VoidCallback onDispatchAsha;

  const AnemiaReferralCard({
    super.key,
    required this.item,
    this.showInspectButton = true,
    this.onInspectPatient,
    required this.onApproveIronSucrose,
    required this.onDispatchAsha,
  });

  Color _tierColor(AnemiaTier tier) => switch (tier) {
        AnemiaTier.severe => ClinicalTheme.p0Red,
        AnemiaTier.moderate => ClinicalTheme.p1Amber,
        AnemiaTier.mild => ClinicalTheme.p2Yellow,
        AnemiaTier.normal => ClinicalTheme.safeGreen,
      };

  String _tierRangeLabel(AnemiaTier tier) => switch (tier) {
        AnemiaTier.severe => 'SEVERE (< 7.0 g/dL)',
        AnemiaTier.moderate => 'MODERATE (7.0–9.9 g/dL)',
        AnemiaTier.mild => 'MILD (10.0–10.9 g/dL)',
        AnemiaTier.normal => 'NORMAL (>= 11.0 g/dL)',
      };

  @override
  Widget build(BuildContext context) {
    final s = item.screening;
    final color = _tierColor(s.anemiaTier);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: s.anemiaTier == AnemiaTier.severe
              ? ClinicalTheme.p0Red.withValues(alpha: 0.6)
              : color.withValues(alpha: 0.35),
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
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color.withValues(alpha: 0.5)),
                ),
                child: Text(
                  'Hb ${s.estimatedHbGdl.toStringAsFixed(1)} g/dL',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  _tierRangeLabel(s.anemiaTier),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
              Text(
                '${item.patientName} (W${item.gestationalWeek})',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: ClinicalTheme.textPrimary,
                ),
              ),
              Text(
                '${item.phcCenter} • ASHA: ${item.ashaWorkerName}',
                style: const TextStyle(
                  fontSize: 12,
                  color: ClinicalTheme.textSecondary,
                ),
              ),
              Text(
                DateFormat('MMM d, HH:mm').format(s.scannedAt.toLocal()),
                style: const TextStyle(
                  fontSize: 11,
                  color: ClinicalTheme.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoBadge(
                icon: Icons.camera_alt_outlined,
                label:
                    'Site: ${s.captureSite == AnemiaCaptureSite.conjunctiva ? 'Conjunctiva' : 'Nailbed'}',
                color: ClinicalTheme.accentBlue,
              ),
              _InfoBadge(
                icon: s.whiteBalanceCalibrated
                    ? Icons.wb_sunny_rounded
                    : Icons.warning_amber_rounded,
                label: s.whiteBalanceCalibrated
                    ? 'White-Balance Calibrated'
                    : 'Uncalibrated Lighting',
                color: s.whiteBalanceCalibrated
                    ? ClinicalTheme.safeGreen
                    : ClinicalTheme.p1Amber,
              ),
              _InfoBadge(
                icon: Icons.verified_outlined,
                label: 'Confidence ${(s.confidenceScore * 100).round()}%',
                color: ClinicalTheme.primaryTeal,
              ),
              if (s.needsIronSucroseReferral)
                const _InfoBadge(
                  icon: Icons.local_hospital_rounded,
                  label: 'Iron-Sucrose / Blood-Bank Review Flagged',
                  color: ClinicalTheme.p0Red,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.end,
            children: [
              if (showInspectButton && onInspectPatient != null)
                OutlinedButton.icon(
                  onPressed: onInspectPatient,
                  icon: const Icon(Icons.person_search_rounded, size: 16),
                  label: const Text('Inspect Patient'),
                ),
              OutlinedButton.icon(
                onPressed: item.ashaFollowUpDispatched ? null : onDispatchAsha,
                icon: Icon(
                  item.ashaFollowUpDispatched
                      ? Icons.mark_chat_read_rounded
                      : Icons.send_to_mobile_rounded,
                  size: 16,
                ),
                label: Text(
                  item.ashaFollowUpDispatched
                      ? 'ASHA Follow-up Sent'
                      : 'Dispatch ASHA Follow-up',
                ),
              ),
              FilledButton.icon(
                onPressed: item.ironSucroseApproved ? null : onApproveIronSucrose,
                style: FilledButton.styleFrom(
                  backgroundColor: item.ironSucroseApproved
                      ? ClinicalTheme.safeGreen
                      : (s.anemiaTier == AnemiaTier.severe
                          ? ClinicalTheme.p0Red
                          : ClinicalTheme.primaryTeal),
                  foregroundColor:
                      item.ironSucroseApproved || s.anemiaTier != AnemiaTier.severe
                          ? Colors.black
                          : Colors.white,
                ),
                icon: Icon(
                  item.ironSucroseApproved
                      ? Icons.verified_rounded
                      : Icons.bloodtype_rounded,
                  size: 16,
                ),
                label: Text(
                  item.ironSucroseApproved
                      ? 'IV Iron Sucrose Approved'
                      : 'Approve IV Iron Sucrose / Blood-Bank Slot',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
