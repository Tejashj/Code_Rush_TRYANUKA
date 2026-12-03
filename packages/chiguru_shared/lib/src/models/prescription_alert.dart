import 'package:equatable/equatable.dart';
import '../enums/risk_severity.dart';

class MedicationRiskItem extends Equatable {
  final String name;
  final String usage;
  final String pregnancySafety;

  const MedicationRiskItem({
    required this.name,
    required this.usage,
    required this.pregnancySafety,
  });

  factory MedicationRiskItem.fromJson(Map<String, dynamic> json) => MedicationRiskItem(
        name: (json['name'] ?? 'Unknown').toString(),
        usage: (json['usage'] ?? 'Usage not specified').toString(),
        pregnancySafety: (json['pregnancy_safety'] ?? 'Safety unknown').toString(),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'usage': usage,
        'pregnancy_safety': pregnancySafety,
      };

  @override
  List<Object?> get props => [name, usage, pregnancySafety];
}

/// OCR + Gemini pregnancy medication safety analysis record.
class PrescriptionAlert extends Equatable {
  final String id;
  final String patientId;
  final String? recordedByUserId;
  final String extractedText;
  final List<MedicationRiskItem> medications;
  final String generalAdvice;
  final RiskSeverity severity;
  final DateTime analyzedAt;

  const PrescriptionAlert({
    required this.id,
    required this.patientId,
    this.recordedByUserId,
    required this.extractedText,
    required this.medications,
    required this.generalAdvice,
    this.severity = RiskSeverity.low,
    required this.analyzedAt,
  });

  factory PrescriptionAlert.fromJson(Map<String, dynamic> json) {
    final medsList = (json['medications'] as List? ?? const [])
        .map((e) => MedicationRiskItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return PrescriptionAlert(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? '').toString(),
      recordedByUserId: json['recorded_by_user_id'] as String?,
      extractedText: (json['extracted_text'] ?? '').toString(),
      medications: medsList,
      generalAdvice: (json['general_advice'] ?? '').toString(),
      severity: RiskSeverity.fromString(json['severity'] as String?),
      analyzedAt: DateTime.tryParse((json['analyzed_at'] ?? '').toString()) ??
          DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patient_id': patientId,
        if (recordedByUserId != null) 'recorded_by_user_id': recordedByUserId,
        'extracted_text': extractedText,
        'medications': medications.map((m) => m.toJson()).toList(),
        'general_advice': generalAdvice,
        'severity': severity.name,
        'analyzed_at': analyzedAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        recordedByUserId,
        extractedText,
        medications,
        generalAdvice,
        severity,
        analyzedAt,
      ];
}
