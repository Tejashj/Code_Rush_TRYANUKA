import 'package:equatable/equatable.dart';

/// Consultation booking between a mother/ASHA and a PHC/FRU doctor.
class CareAppointment extends Equatable {
  final String id;
  final String patientId;
  final String? doctorId;
  final String facilityName;
  final DateTime scheduledAt;
  final String consultationType; // in_person_phc | teleconsult | urgent_referral
  final String status; // requested | confirmed | completed | cancelled
  final String? attachedVitalsSummary;
  final String? doctorNotes;

  const CareAppointment({
    required this.id,
    required this.patientId,
    this.doctorId,
    required this.facilityName,
    required this.scheduledAt,
    this.consultationType = 'in_person_phc',
    this.status = 'requested',
    this.attachedVitalsSummary,
    this.doctorNotes,
  });

  factory CareAppointment.fromJson(Map<String, dynamic> json) {
    return CareAppointment(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      doctorId: (json['doctor_id'] ?? json['doctorId'])?.toString(),
      facilityName:
          (json['facility_name'] ?? json['facilityName'] ?? '').toString(),
      scheduledAt: DateTime.tryParse(
            (json['scheduled_at'] ?? json['scheduledAt'] ?? '').toString(),
          ) ??
          DateTime.now().toUtc(),
      consultationType: (json['consultation_type'] ??
              json['consultationType'] ??
              'in_person_phc')
          .toString(),
      status: (json['status'] ?? 'requested').toString(),
      attachedVitalsSummary: (json['attached_vitals_summary'] ??
              json['attachedVitalsSummary'])
          ?.toString(),
      doctorNotes: (json['doctor_notes'] ?? json['doctorNotes'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patient_id': patientId,
        if (doctorId != null) 'doctor_id': doctorId,
        'facility_name': facilityName,
        'scheduled_at': scheduledAt.toIso8601String(),
        'consultation_type': consultationType,
        'status': status,
        if (attachedVitalsSummary != null)
          'attached_vitals_summary': attachedVitalsSummary,
        if (doctorNotes != null) 'doctor_notes': doctorNotes,
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        doctorId,
        facilityName,
        scheduledAt,
        consultationType,
        status,
        attachedVitalsSummary,
        doctorNotes,
      ];
}
