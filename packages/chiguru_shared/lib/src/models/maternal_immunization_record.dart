import 'package:equatable/equatable.dart';

/// Maternal immunization schedule entry and administration record.
class MaternalImmunizationRecord extends Equatable {
  final String id;
  final String patientId;
  final String vaccineCode; // TT_1 | TT_2 | TT_BOOSTER | TDAP | INFLUENZA
  final int dueGestationalWeek;
  final String status; // upcoming | due_now | administered | overdue
  final DateTime? administeredDate;
  final String? administeredByFacility;
  final String? batchNumber;
  final String? smsReminderDrafted;

  const MaternalImmunizationRecord({
    required this.id,
    required this.patientId,
    required this.vaccineCode,
    required this.dueGestationalWeek,
    this.status = 'upcoming',
    this.administeredDate,
    this.administeredByFacility,
    this.batchNumber,
    this.smsReminderDrafted,
  });

  factory MaternalImmunizationRecord.fromJson(Map<String, dynamic> json) {
    final rawAdminDate =
        json['administered_date'] ?? json['administeredDate'];
    return MaternalImmunizationRecord(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      vaccineCode:
          (json['vaccine_code'] ?? json['vaccineCode'] ?? '').toString(),
      dueGestationalWeek: ((json['due_gestational_week'] ??
                  json['dueGestationalWeek'] ??
                  0) as num)
              .toInt(),
      status: (json['status'] ?? 'upcoming').toString(),
      administeredDate: rawAdminDate != null
          ? DateTime.tryParse(rawAdminDate.toString())
          : null,
      administeredByFacility: (json['administered_by_facility'] ??
              json['administeredByFacility'])
          ?.toString(),
      batchNumber: (json['batch_number'] ?? json['batchNumber'])?.toString(),
      smsReminderDrafted:
          (json['sms_reminder_drafted'] ?? json['smsReminderDrafted'])
              ?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patient_id': patientId,
        'vaccine_code': vaccineCode,
        'due_gestational_week': dueGestationalWeek,
        'status': status,
        if (administeredDate != null)
          'administered_date': administeredDate!.toIso8601String(),
        if (administeredByFacility != null)
          'administered_by_facility': administeredByFacility,
        if (batchNumber != null) 'batch_number': batchNumber,
        if (smsReminderDrafted != null)
          'sms_reminder_drafted': smsReminderDrafted,
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        vaccineCode,
        dueGestationalWeek,
        status,
        administeredDate,
        administeredByFacility,
        batchNumber,
        smsReminderDrafted,
      ];
}
