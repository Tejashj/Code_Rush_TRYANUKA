import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/clinical_theme.dart';
import '../models/triage_alert_item.dart';

class TriageAlertCard extends StatelessWidget {
  final TriageAlertItem item;
  final List<MaternalProfile> doctors;
  final VoidCallback onInspectPatient;
  final VoidCallback onAcknowledge;
  final VoidCallback onNotifyDevices;
  final ValueChanged<MaternalProfile> onAssignDoctor;

  const TriageAlertCard({
    super.key,
    required this.item,
    required this.doctors,
    required this.onInspectPatient,
    required this.onAcknowledge,
    required this.onNotifyDevices,
    required this.onAssignDoctor,
  });

  @override
  Widget build(BuildContext context) {
    final packet = item.packet;
    final sevColor = ClinicalTheme.severityColor(item.severity);
    final timeStr = DateFormat('HH:mm').format(packet.recordedAt.toLocal());
    final dateStr = DateFormat('MMM d').format(packet.recordedAt.toLocal());

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: item.isAcknowledged
            ? ClinicalTheme.bgSurface.withValues(alpha: 0.75)
            : ClinicalTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: item.isAcknowledged
              ? ClinicalTheme.borderSubtle
              : sevColor.withValues(alpha: 0.45),
        ),
        boxShadow: item.isAcknowledged
            ? null
            : [
                BoxShadow(
                  color: sevColor.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: item.isAcknowledged ? ClinicalTheme.textMuted : sevColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _TierBadge(
                          tier: item.priorityTier,
                          color: sevColor,
                          acknowledged: item.isAcknowledged,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    item.patientName,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: ClinicalTheme.textPrimary,
                                    ),
                                  ),
                                  _MetadataChip(
                                    icon: Icons.local_hospital_outlined,
                                    label: packet.district ?? 'Chiguru PHC',
                                  ),
                                  _MetadataChip(
                                    icon: Icons.sensors_rounded,
                                    label: item.channelLabel,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${packet.alertType} • Device ${packet.deviceId}'
                                '${item.ashaWorkerName != null ? ' • ASHA: ${item.ashaWorkerName}' : ''}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: ClinicalTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              timeStr,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: ClinicalTheme.textPrimary,
                              ),
                            ),
                            Text(
                              dateStr,
                              style: const TextStyle(
                                fontSize: 11,
                                color: ClinicalTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (packet.notes.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        packet.notes,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          color: ClinicalTheme.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (packet.systolicBp != null && packet.diastolicBp != null)
                          _VitalPill(
                            icon: Icons.bloodtype_rounded,
                            label:
                                'BP ${packet.systolicBp!.round()}/${packet.diastolicBp!.round()} mmHg',
                            color: ClinicalTheme.accentBlue,
                          ),
                        if (packet.heartRate != null)
                          _VitalPill(
                            icon: Icons.favorite_rounded,
                            label: 'HR ${packet.heartRate!.round()} bpm',
                            color: ClinicalTheme.p0Red,
                          ),
                        if (packet.spo2 != null)
                          _VitalPill(
                            icon: Icons.air_rounded,
                            label: 'SpO₂ ${packet.spo2!.toStringAsFixed(1)}%',
                            color: ClinicalTheme.primaryTeal,
                          ),
                        if (packet.temperature != null)
                          _VitalPill(
                            icon: Icons.thermostat_rounded,
                            label: '${packet.temperature!.toStringAsFixed(1)}°C',
                            color: ClinicalTheme.p1Amber,
                          ),
                        _VitalPill(
                          icon: Icons.analytics_outlined,
                          label: 'Risk ${packet.riskScore.toStringAsFixed(0)}/100',
                          color: sevColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _DoctorAssignmentMenu(
                          assignedDoctorName: item.assignedDoctorName,
                          doctors: doctors,
                          onSelected: onAssignDoctor,
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: onInspectPatient,
                              icon: const Icon(Icons.person_search_rounded, size: 16),
                              label: const Text('Inspect Patient'),
                            ),
                            OutlinedButton.icon(
                              onPressed: onNotifyDevices,
                              icon: Icon(
                                item.fcmNotified
                                    ? Icons.mark_chat_read_rounded
                                    : Icons.send_to_mobile_rounded,
                                size: 16,
                              ),
                              label: Text(
                                item.fcmNotified ? 'FCM Sent' : 'Notify Mother/ASHA',
                              ),
                            ),
                            FilledButton.icon(
                              onPressed: item.isAcknowledged ? null : onAcknowledge,
                              style: FilledButton.styleFrom(
                                backgroundColor: item.isAcknowledged
                                    ? ClinicalTheme.bgElevated
                                    : sevColor,
                                foregroundColor: item.isAcknowledged
                                    ? ClinicalTheme.textMuted
                                    : Colors.black,
                              ),
                              icon: Icon(
                                item.isAcknowledged
                                    ? Icons.verified_rounded
                                    : Icons.check_circle_outline_rounded,
                                size: 16,
                              ),
                              label: Text(
                                item.isAcknowledged ? 'Acknowledged' : 'Acknowledge',
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TierBadge extends StatelessWidget {
  final String tier;
  final Color color;
  final bool acknowledged;

  const _TierBadge({
    required this.tier,
    required this.color,
    required this.acknowledged,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = acknowledged ? ClinicalTheme.textMuted : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: effectiveColor.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: effectiveColor.withValues(alpha: 0.5)),
      ),
      child: Text(
        tier,
        style: TextStyle(
          color: effectiveColor,
          fontSize: 12,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}

class _MetadataChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetadataChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgElevated,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: ClinicalTheme.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: ClinicalTheme.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: ClinicalTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _VitalPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _VitalPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.25)),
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
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _DoctorAssignmentMenu extends StatelessWidget {
  final String? assignedDoctorName;
  final List<MaternalProfile> doctors;
  final ValueChanged<MaternalProfile> onSelected;

  const _DoctorAssignmentMenu({
    required this.assignedDoctorName,
    required this.doctors,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<MaternalProfile>(
      tooltip: 'Assign PHC Doctor',
      onSelected: onSelected,
      itemBuilder: (context) => doctors
          .map(
            (doc) => PopupMenuItem<MaternalProfile>(
              value: doc,
              child: Text('${doc.fullName} (${doc.district ?? 'PHC'})'),
            ),
          )
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: ClinicalTheme.bgElevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: ClinicalTheme.borderSubtle),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.medical_services_outlined,
              size: 14,
              color: ClinicalTheme.primaryTeal,
            ),
            const SizedBox(width: 6),
            Text(
              assignedDoctorName ?? 'Assign Doctor',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: assignedDoctorName != null
                    ? ClinicalTheme.textPrimary
                    : ClinicalTheme.p1Amber,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.arrow_drop_down_rounded,
              size: 16,
              color: ClinicalTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
