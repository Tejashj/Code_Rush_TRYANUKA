import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:equatable/equatable.dart';

/// Desktop triage wrapper around [MedMeshEmergencyPacket] carrying cohort
/// attribution, channel provenance, and doctor assignment state.
class TriageAlertItem extends Equatable {
  final MedMeshEmergencyPacket packet;
  final String patientName;
  final String? ashaWorkerName;
  final String channelLabel;
  final String syncState;
  final String? assignedDoctorId;
  final String? assignedDoctorName;
  final DateTime? acknowledgedAt;
  final bool fcmNotified;

  const TriageAlertItem({
    required this.packet,
    required this.patientName,
    this.ashaWorkerName,
    required this.channelLabel,
    this.syncState = 'synced',
    this.assignedDoctorId,
    this.assignedDoctorName,
    this.acknowledgedAt,
    this.fcmNotified = false,
  });

  String get alertId => packet.alertId;
  String get patientId => packet.patientId;
  RiskSeverity get severity => packet.severity;
  String get priorityTier => packet.priorityTier;
  bool get isAcknowledged => packet.acknowledged;
  bool get isUnacknowledgedP0 =>
      !packet.acknowledged && packet.severity == RiskSeverity.critical;

  TriageAlertItem copyWith({
    MedMeshEmergencyPacket? packet,
    String? patientName,
    String? ashaWorkerName,
    String? channelLabel,
    String? syncState,
    String? assignedDoctorId,
    String? assignedDoctorName,
    DateTime? acknowledgedAt,
    bool? fcmNotified,
  }) {
    return TriageAlertItem(
      packet: packet ?? this.packet,
      patientName: patientName ?? this.patientName,
      ashaWorkerName: ashaWorkerName ?? this.ashaWorkerName,
      channelLabel: channelLabel ?? this.channelLabel,
      syncState: syncState ?? this.syncState,
      assignedDoctorId: assignedDoctorId ?? this.assignedDoctorId,
      assignedDoctorName: assignedDoctorName ?? this.assignedDoctorName,
      acknowledgedAt: acknowledgedAt ?? this.acknowledgedAt,
      fcmNotified: fcmNotified ?? this.fcmNotified,
    );
  }

  TriageAlertItem markAcknowledged({DateTime? at}) {
    final updatedPacket = MedMeshEmergencyPacket(
      alertId: packet.alertId,
      patientId: packet.patientId,
      recordedByUserId: packet.recordedByUserId,
      district: packet.district,
      deviceId: packet.deviceId,
      alertType: packet.alertType,
      riskScore: packet.riskScore,
      severity: packet.severity,
      priorityTier: packet.priorityTier,
      systolicBp: packet.systolicBp,
      diastolicBp: packet.diastolicBp,
      heartRate: packet.heartRate,
      spo2: packet.spo2,
      temperature: packet.temperature,
      latitude: packet.latitude,
      longitude: packet.longitude,
      notes: packet.notes,
      acknowledged: true,
      recordedAt: packet.recordedAt,
    );
    return copyWith(
      packet: updatedPacket,
      syncState: 'acknowledged',
      acknowledgedAt: at ?? DateTime.now().toUtc(),
    );
  }

  @override
  List<Object?> get props => [
        packet,
        patientName,
        ashaWorkerName,
        channelLabel,
        syncState,
        assignedDoctorId,
        acknowledgedAt,
        fcmNotified,
      ];
}
