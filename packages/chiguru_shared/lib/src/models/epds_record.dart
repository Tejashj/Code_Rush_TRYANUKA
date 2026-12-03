import 'package:equatable/equatable.dart';
import '../enums/risk_severity.dart';

/// Edinburgh Postnatal Depression Scale (EPDS) screening record.
class EpdsRecord extends Equatable {
  final String id;
  final String patientId;
  final String? recordedByUserId;
  final List<int> answers;
  final int totalScore; // 0..30
  final bool isEmergencyLocked;
  final RiskSeverity severity;
  final DateTime recordedAt;

  const EpdsRecord({
    required this.id,
    required this.patientId,
    this.recordedByUserId,
    required this.answers,
    required this.totalScore,
    required this.isEmergencyLocked,
    required this.severity,
    required this.recordedAt,
  });

  factory EpdsRecord.fromJson(Map<String, dynamic> json) {
    final score = ((json['total_score'] ?? json['totalScore'] ?? 0) as num).toInt();
    final locked = (json['is_emergency_locked'] ?? json['isEmergencyLocked']) == true;
    return EpdsRecord(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? '').toString(),
      recordedByUserId: json['recorded_by_user_id'] as String?,
      answers: List<int>.from((json['answers'] as List? ?? const []).map((e) => (e as num).toInt())),
      totalScore: score,
      isEmergencyLocked: locked,
      severity: locked
          ? RiskSeverity.critical
          : (score >= 10 ? RiskSeverity.high : RiskSeverity.low),
      recordedAt: DateTime.tryParse((json['recorded_at'] ?? json['date'] ?? '').toString()) ??
          DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patient_id': patientId,
        if (recordedByUserId != null) 'recorded_by_user_id': recordedByUserId,
        'answers': answers,
        'total_score': totalScore,
        'is_emergency_locked': isEmergencyLocked,
        'severity': severity.name,
        'recorded_at': recordedAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        recordedByUserId,
        answers,
        totalScore,
        isEmergencyLocked,
        severity,
        recordedAt,
      ];
}
