import 'package:equatable/equatable.dart';
import '../enums/risk_severity.dart';

/// Unified payload for subjective symptom & preeclampsia risk check-ins.
class SubjectiveCheckin extends Equatable {
  final String id;
  final String patientId;
  final String? recordedByUserId;
  final String headacheLocation; // 'none', 'forehead', 'baseOfNeck'
  final int airHungerScore; // 1..10
  final int hydrationColorHex;
  final int wrongnessScore; // 1..10
  final int nestingScore; // 1..10
  final double blurSeverity; // 0..1
  final bool hasScotoma;
  final int scotomaCount;
  final double photopsiaIntensity; // 0..1
  final bool diplopiaPresent;
  final int onsetDurationMinutes;
  final int estimatedSystolic;
  final int estimatedDiastolic;
  final String pittingEdemaDepth; // 'none', 'mild2mm', 'moderate4mm', 'severe8mm'
  final RiskSeverity severity;
  final DateTime recordedAt;

  const SubjectiveCheckin({
    required this.id,
    required this.patientId,
    this.recordedByUserId,
    required this.headacheLocation,
    required this.airHungerScore,
    required this.hydrationColorHex,
    required this.wrongnessScore,
    required this.nestingScore,
    required this.blurSeverity,
    required this.hasScotoma,
    required this.scotomaCount,
    required this.photopsiaIntensity,
    required this.diplopiaPresent,
    required this.onsetDurationMinutes,
    required this.estimatedSystolic,
    required this.estimatedDiastolic,
    required this.pittingEdemaDepth,
    required this.severity,
    required this.recordedAt,
  });

  factory SubjectiveCheckin.fromJson(Map<String, dynamic> json) => SubjectiveCheckin(
        id: (json['id'] ?? '').toString(),
        patientId: (json['patient_id'] ?? '').toString(),
        recordedByUserId: json['recorded_by_user_id'] as String?,
        headacheLocation: (json['headache_location'] ?? 'none').toString(),
        airHungerScore: ((json['air_hunger_score'] ?? 1) as num).toInt(),
        hydrationColorHex: ((json['hydration_color_hex'] ?? 0xFFFFFDD0) as num).toInt(),
        wrongnessScore: ((json['wrongness_score'] ?? 1) as num).toInt(),
        nestingScore: ((json['nesting_score'] ?? 1) as num).toInt(),
        blurSeverity: ((json['blur_severity'] ?? 0) as num).toDouble(),
        hasScotoma: json['has_scotoma'] == true,
        scotomaCount: ((json['scotoma_count'] ?? 0) as num).toInt(),
        photopsiaIntensity: ((json['photopsia_intensity'] ?? 0) as num).toDouble(),
        diplopiaPresent: json['diplopia_present'] == true,
        onsetDurationMinutes: ((json['onset_duration_minutes'] ?? 0) as num).toInt(),
        estimatedSystolic: ((json['estimated_systolic'] ?? 110) as num).toInt(),
        estimatedDiastolic: ((json['estimated_diastolic'] ?? 70) as num).toInt(),
        pittingEdemaDepth: (json['pitting_edema_depth'] ?? 'none').toString(),
        severity: RiskSeverity.fromString(json['severity'] as String?),
        recordedAt: DateTime.tryParse((json['recorded_at'] ?? '').toString()) ??
            DateTime.now().toUtc(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'patient_id': patientId,
        if (recordedByUserId != null) 'recorded_by_user_id': recordedByUserId,
        'headache_location': headacheLocation,
        'air_hunger_score': airHungerScore,
        'hydration_color_hex': hydrationColorHex,
        'wrongness_score': wrongnessScore,
        'nesting_score': nestingScore,
        'blur_severity': blurSeverity,
        'has_scotoma': hasScotoma,
        'scotoma_count': scotomaCount,
        'photopsia_intensity': photopsiaIntensity,
        'diplopia_present': diplopiaPresent,
        'onset_duration_minutes': onsetDurationMinutes,
        'estimated_systolic': estimatedSystolic,
        'estimated_diastolic': estimatedDiastolic,
        'pitting_edema_depth': pittingEdemaDepth,
        'severity': severity.name,
        'recorded_at': recordedAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        recordedByUserId,
        headacheLocation,
        airHungerScore,
        hydrationColorHex,
        wrongnessScore,
        nestingScore,
        blurSeverity,
        hasScotoma,
        scotomaCount,
        photopsiaIntensity,
        diplopiaPresent,
        onsetDurationMinutes,
        estimatedSystolic,
        estimatedDiastolic,
        pittingEdemaDepth,
        severity,
        recordedAt,
      ];
}
