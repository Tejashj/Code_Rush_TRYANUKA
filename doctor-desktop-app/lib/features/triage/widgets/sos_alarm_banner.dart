import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/clinical_theme.dart';
import '../models/triage_alert_item.dart';

/// High-contrast P0 emergency banner migrated and upgraded from legacy
/// `SosAlarmOverlay` for desktop multi-pane clinical workflows.
class SosAlarmBanner extends StatelessWidget {
  final TriageAlertItem alert;
  final bool muted;
  final VoidCallback onToggleMute;
  final VoidCallback onAcknowledge;
  final VoidCallback onInspect;

  const SosAlarmBanner({
    super.key,
    required this.alert,
    required this.muted,
    required this.onToggleMute,
    required this.onAcknowledge,
    required this.onInspect,
  });

  @override
  Widget build(BuildContext context) {
    final packet = alert.packet;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 14, 20, 4),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ClinicalTheme.p0Red.withValues(alpha: 0.25),
            ClinicalTheme.p0Red.withValues(alpha: 0.12),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ClinicalTheme.p0Red, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: ClinicalTheme.p0Red,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.emergency_rounded,
              color: Colors.white,
              size: 22,
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(begin: const Offset(0.95, 0.95), end: const Offset(1.06, 1.06), duration: 700.ms),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'P0 CRITICAL SOS • ${alert.patientName} (${packet.district ?? 'Chiguru PHC'})',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${packet.alertType} • Risk ${packet.riskScore.toStringAsFixed(0)}/100 • ${alert.channelLabel}',
                  style: const TextStyle(
                    color: Color(0xFFFFD6D9),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: onToggleMute,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
            ),
            icon: Icon(
              muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
              size: 16,
            ),
            label: Text(muted ? 'Unmute Chime' : 'Mute Chime'),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: onInspect,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
            ),
            icon: const Icon(Icons.open_in_new_rounded, size: 16),
            label: const Text('Inspect'),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: onAcknowledge,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: ClinicalTheme.p0Red,
            ),
            icon: const Icon(Icons.check_rounded, size: 16),
            label: const Text(
              'Acknowledge P0',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
