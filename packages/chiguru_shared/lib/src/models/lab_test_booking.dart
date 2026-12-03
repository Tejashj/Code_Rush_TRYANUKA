import 'package:equatable/equatable.dart';

/// Clinical laboratory panel booking and result status for antenatal care.
class LabTestBooking extends Equatable {
  final String id;
  final String patientId;
  final String? orderedByDoctorId;
  final String testPanelName; // e.g., CBC + Hb, 75g OGTT DIPSI, TSH Thyroid, Urine Albumin
  final String collectionMode; // phc_lab | asha_home_sample
  final DateTime scheduledDate;
  final String status; // booked | sample_collected | processing | result_ready
  final String? resultSummary;
  final bool abnormalFlag;

  const LabTestBooking({
    required this.id,
    required this.patientId,
    this.orderedByDoctorId,
    required this.testPanelName,
    this.collectionMode = 'phc_lab',
    required this.scheduledDate,
    this.status = 'booked',
    this.resultSummary,
    this.abnormalFlag = false,
  });

  factory LabTestBooking.fromJson(Map<String, dynamic> json) {
    return LabTestBooking(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      orderedByDoctorId:
          (json['ordered_by_doctor_id'] ?? json['orderedByDoctorId'])
              ?.toString(),
      testPanelName:
          (json['test_panel_name'] ?? json['testPanelName'] ?? '').toString(),
      collectionMode:
          (json['collection_mode'] ?? json['collectionMode'] ?? 'phc_lab')
              .toString(),
      scheduledDate: DateTime.tryParse(
            (json['scheduled_date'] ?? json['scheduledDate'] ?? '').toString(),
          ) ??
          DateTime.now().toUtc(),
      status: (json['status'] ?? 'booked').toString(),
      resultSummary:
          (json['result_summary'] ?? json['resultSummary'])?.toString(),
      abnormalFlag:
          json['abnormal_flag'] == true || json['abnormalFlag'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patient_id': patientId,
        if (orderedByDoctorId != null)
          'ordered_by_doctor_id': orderedByDoctorId,
        'test_panel_name': testPanelName,
        'collection_mode': collectionMode,
        'scheduled_date': scheduledDate.toIso8601String(),
        'status': status,
        if (resultSummary != null) 'result_summary': resultSummary,
        'abnormal_flag': abnormalFlag,
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        orderedByDoctorId,
        testPanelName,
        collectionMode,
        scheduledDate,
        status,
        resultSummary,
        abnormalFlag,
      ];
}
