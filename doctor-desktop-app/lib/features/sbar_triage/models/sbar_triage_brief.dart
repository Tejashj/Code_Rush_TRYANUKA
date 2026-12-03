import 'package:equatable/equatable.dart';

class SbarTriageBrief extends Equatable {
  final String patientId;
  final String situation;
  final String background;
  final String assessment;
  final String recommendation;
  final String disclaimer;
  final String sourceLabel;
  final DateTime generatedAt;
  final bool dispatchedToAsha;
  final DateTime? dispatchedAt;

  const SbarTriageBrief({
    required this.patientId,
    required this.situation,
    required this.background,
    required this.assessment,
    required this.recommendation,
    required this.disclaimer,
    required this.sourceLabel,
    required this.generatedAt,
    this.dispatchedToAsha = false,
    this.dispatchedAt,
  });

  SbarTriageBrief copyWith({
    bool? dispatchedToAsha,
    DateTime? dispatchedAt,
  }) {
    return SbarTriageBrief(
      patientId: patientId,
      situation: situation,
      background: background,
      assessment: assessment,
      recommendation: recommendation,
      disclaimer: disclaimer,
      sourceLabel: sourceLabel,
      generatedAt: generatedAt,
      dispatchedToAsha: dispatchedToAsha ?? this.dispatchedToAsha,
      dispatchedAt: dispatchedAt ?? this.dispatchedAt,
    );
  }

  @override
  List<Object?> get props => [
        patientId,
        situation,
        background,
        assessment,
        recommendation,
        disclaimer,
        sourceLabel,
        generatedAt,
        dispatchedToAsha,
        dispatchedAt,
      ];
}
