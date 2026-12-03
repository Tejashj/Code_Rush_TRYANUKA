import 'package:equatable/equatable.dart';
import '../enums/risk_severity.dart';
import 'subjective_checkin.dart';

/// Output of offline Kannada/Hindi/English voice-to-symptom triage.
class VoiceTriageResult extends Equatable {
  final String id;
  final String patientId;
  final String? recordedByUserId;
  final String transcript;
  final String detectedLanguage; // 'kn', 'hi', 'en'
  final Map<String, dynamic> extractedSymptoms;
  final RiskSeverity urgencyLevel;
  final SubjectiveCheckin? autoFilledCheckin;
  final bool triggeredSos;
  final DateTime recordedAt;

  const VoiceTriageResult({
    this.id = '',
    this.patientId = '',
    this.recordedByUserId,
    required this.transcript,
    required this.detectedLanguage,
    required this.extractedSymptoms,
    required this.urgencyLevel,
    this.autoFilledCheckin,
    this.triggeredSos = false,
    required this.recordedAt,
  });

  factory VoiceTriageResult.fromJson(Map<String, dynamic> json) {
    final rawSymptoms = json['extracted_symptoms'] ?? json['extractedSymptoms'];
    final rawCheckin = json['auto_filled_checkin'] ?? json['autoFilledCheckin'];

    return VoiceTriageResult(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      recordedByUserId: (json['recorded_by_user_id'] ?? json['recordedByUserId']) as String?,
      transcript: (json['transcript'] ?? '').toString(),
      detectedLanguage: (json['detected_language'] ?? json['detectedLanguage'] ?? 'en').toString(),
      extractedSymptoms: rawSymptoms is Map
          ? Map<String, dynamic>.from(rawSymptoms)
          : const <String, dynamic>{},
      urgencyLevel: RiskSeverity.fromString(
        (json['urgency_level'] ?? json['urgencyLevel']) as String?,
      ),
      autoFilledCheckin: rawCheckin is Map
          ? SubjectiveCheckin.fromJson(Map<String, dynamic>.from(rawCheckin))
          : null,
      triggeredSos: json['triggered_sos'] == true || json['triggeredSos'] == true,
      recordedAt: DateTime.tryParse((json['recorded_at'] ?? json['recordedAt'] ?? '').toString()) ??
          DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'patient_id': patientId,
        if (recordedByUserId != null) 'recorded_by_user_id': recordedByUserId,
        'transcript': transcript,
        'detected_language': detectedLanguage,
        'extracted_symptoms': extractedSymptoms,
        'urgency_level': urgencyLevel.name,
        if (autoFilledCheckin != null) 'auto_filled_checkin': autoFilledCheckin!.toJson(),
        'triggered_sos': triggeredSos,
        'recorded_at': recordedAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        recordedByUserId,
        transcript,
        detectedLanguage,
        extractedSymptoms,
        urgencyLevel,
        autoFilledCheckin,
        triggeredSos,
        recordedAt,
      ];
}
