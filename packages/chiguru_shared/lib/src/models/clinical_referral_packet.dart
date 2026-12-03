import 'package:equatable/equatable.dart';

/// Official RCH / NHM maternal referral handover packet exported for receiving
/// CHC-FRU / District Tertiary Obstetric & NICU teams.
class ClinicalReferralPacket extends Equatable {
  final String packetId;
  final String patientId;
  final String patientName;
  final int gestationalWeeks;
  final String originFacility;
  final String destinationFacility;
  final String urgencyTier; // P0, P1, P2, P3
  final String sbarSummary;
  final String latestVitalsSummary;
  final List<String> activeRiskFlags;
  final String transportPlanId;
  final DateTime generatedAt;
  final String authorizedDoctorName;

  const ClinicalReferralPacket({
    required this.packetId,
    required this.patientId,
    required this.patientName,
    required this.gestationalWeeks,
    required this.originFacility,
    required this.destinationFacility,
    required this.urgencyTier,
    required this.sbarSummary,
    required this.latestVitalsSummary,
    required this.activeRiskFlags,
    required this.transportPlanId,
    required this.generatedAt,
    required this.authorizedDoctorName,
  });

  factory ClinicalReferralPacket.fromJson(Map<String, dynamic> json) {
    final rawFlags = json['active_risk_flags'] ?? json['activeRiskFlags'];
    final flags = rawFlags is List
        ? rawFlags.map((e) => e.toString()).toList()
        : const <String>[];

    return ClinicalReferralPacket(
      packetId: (json['packet_id'] ?? json['packetId'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      patientName: (json['patient_name'] ?? json['patientName'] ?? '').toString(),
      gestationalWeeks:
          ((json['gestational_weeks'] ?? json['gestationalWeeks'] ?? 0) as num)
              .toInt(),
      originFacility:
          (json['origin_facility'] ?? json['originFacility'] ?? '').toString(),
      destinationFacility: (json['destination_facility'] ??
              json['destinationFacility'] ??
              '')
          .toString(),
      urgencyTier:
          (json['urgency_tier'] ?? json['urgencyTier'] ?? 'P1').toString(),
      sbarSummary:
          (json['sbar_summary'] ?? json['sbarSummary'] ?? '').toString(),
      latestVitalsSummary: (json['latest_vitals_summary'] ??
              json['latestVitalsSummary'] ??
              '')
          .toString(),
      activeRiskFlags: flags,
      transportPlanId: (json['transport_plan_id'] ??
              json['transportPlanId'] ??
              '')
          .toString(),
      generatedAt: DateTime.tryParse(
            (json['generated_at'] ?? json['generatedAt'] ?? '').toString(),
          ) ??
          DateTime.now().toUtc(),
      authorizedDoctorName: (json['authorized_doctor_name'] ??
              json['authorizedDoctorName'] ??
              'PHC Medical Officer')
          .toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'packet_id': packetId,
        'patient_id': patientId,
        'patient_name': patientName,
        'gestational_weeks': gestationalWeeks,
        'origin_facility': originFacility,
        'destination_facility': destinationFacility,
        'urgency_tier': urgencyTier,
        'sbar_summary': sbarSummary,
        'latest_vitals_summary': latestVitalsSummary,
        'active_risk_flags': activeRiskFlags,
        'transport_plan_id': transportPlanId,
        'generated_at': generatedAt.toIso8601String(),
        'authorized_doctor_name': authorizedDoctorName,
      };

  @override
  List<Object?> get props => [
        packetId,
        patientId,
        patientName,
        gestationalWeeks,
        originFacility,
        destinationFacility,
        urgencyTier,
        sbarSummary,
        latestVitalsSummary,
        activeRiskFlags,
        transportPlanId,
        generatedAt,
        authorizedDoctorName,
      ];
}
