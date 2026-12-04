import 'package:equatable/equatable.dart';

/// Multi-agent maternal specialist concierge message and safety audit record.
class SpecialistAgentMessage extends Equatable {
  final String id;
  final String patientId;
  final String sessionId;
  final String agentPersona; // mental_health_epds | nutrition_chiguru | prenatal_yoga | medication_explainer | lactation_postpartum | welfare_schemes
  final String language; // kn | hi | en
  final String userQuery;
  final String agentResponse;
  final bool safetyGuardrailTriggered;
  final bool escalatedToDoctor;
  final DateTime createdAt;

  const SpecialistAgentMessage({
    required this.id,
    required this.patientId,
    required this.sessionId,
    required this.agentPersona,
    this.language = 'en',
    required this.userQuery,
    required this.agentResponse,
    this.safetyGuardrailTriggered = false,
    this.escalatedToDoctor = false,
    required this.createdAt,
  });

  factory SpecialistAgentMessage.fromJson(Map<String, dynamic> json) {
    return SpecialistAgentMessage(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      sessionId: (json['session_id'] ?? json['sessionId'] ?? '').toString(),
      agentPersona:
          (json['agent_persona'] ?? json['agentPersona'] ?? '').toString(),
      language: (json['language'] ?? 'en').toString(),
      userQuery: (json['user_query'] ?? json['userQuery'] ?? '').toString(),
      agentResponse:
          (json['agent_response'] ?? json['agentResponse'] ?? '').toString(),
      safetyGuardrailTriggered: json['safety_guardrail_triggered'] == true ||
          json['safetyGuardrailTriggered'] == true,
      escalatedToDoctor: json['escalated_to_doctor'] == true ||
          json['escalatedToDoctor'] == true,
      createdAt: DateTime.tryParse(
            (json['created_at'] ?? json['createdAt'] ?? '').toString(),
          ) ??
          DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patient_id': patientId,
        'session_id': sessionId,
        'agent_persona': agentPersona,
        'language': language,
        'user_query': userQuery,
        'agent_response': agentResponse,
        'safety_guardrail_triggered': safetyGuardrailTriggered,
        'escalated_to_doctor': escalatedToDoctor,
        'created_at': createdAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        sessionId,
        agentPersona,
        language,
        userQuery,
        agentResponse,
        safetyGuardrailTriggered,
        escalatedToDoctor,
        createdAt,
      ];
}
