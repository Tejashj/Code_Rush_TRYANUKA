import 'package:equatable/equatable.dart';

enum FetalPresentation {
  cephalic('cephalic'),
  breech('breech'),
  transverse('transverse');

  const FetalPresentation(this.dbValue);
  final String dbValue;

  static FetalPresentation fromString(String? value) {
    for (final v in values) {
      if (v.dbValue == value || v.name == value) return v;
    }
    return FetalPresentation.cephalic;
  }
}

enum UterineToneState {
  relaxed('relaxed'),
  braxtonHicks('braxton_hicks'),
  activeContraction('active_contraction');

  const UterineToneState(this.dbValue);
  final String dbValue;

  static UterineToneState fromString(String? value) {
    for (final v in values) {
      if (v.dbValue == value || v.name == value) return v;
    }
    return UterineToneState.relaxed;
  }
}

/// 4D Longitudinal Fetal & Womb Digital Twin snapshot capturing biometric
/// dimensions (Hadlock/INTERGROWTH-21st), placental perfusion, fetal heart rate,
/// presentation, uterine tone, and projected +72h forecast state.
class FetalWombTwinSnapshot extends Equatable {
  final String id;
  final String patientId;
  final DateTime recordedAt;
  final int gestationalWeeks;
  final double estimatedFetalWeightGrams;
  final double growthPercentile;
  final double biparietalDiameterMm;
  final double headCircumferenceMm;
  final double abdominalCircumferenceMm;
  final double femurLengthMm;
  final double fetalHeartRateBpm;
  final double placentalPerfusionScore;
  final double amnioticFluidIndexCm;
  final FetalPresentation fetalPresentation;
  final UterineToneState uterineToneState;
  final double movementActivityLevel;
  final String clinicalStageNotes;
  final bool isProjectedForecast;

  const FetalWombTwinSnapshot({
    required this.id,
    required this.patientId,
    required this.recordedAt,
    required this.gestationalWeeks,
    required this.estimatedFetalWeightGrams,
    required this.growthPercentile,
    required this.biparietalDiameterMm,
    required this.headCircumferenceMm,
    required this.abdominalCircumferenceMm,
    required this.femurLengthMm,
    required this.fetalHeartRateBpm,
    required this.placentalPerfusionScore,
    required this.amnioticFluidIndexCm,
    required this.fetalPresentation,
    required this.uterineToneState,
    required this.movementActivityLevel,
    required this.clinicalStageNotes,
    this.isProjectedForecast = false,
  });

  FetalWombTwinSnapshot copyWith({
    String? id,
    String? patientId,
    DateTime? recordedAt,
    int? gestationalWeeks,
    double? estimatedFetalWeightGrams,
    double? growthPercentile,
    double? biparietalDiameterMm,
    double? headCircumferenceMm,
    double? abdominalCircumferenceMm,
    double? femurLengthMm,
    double? fetalHeartRateBpm,
    double? placentalPerfusionScore,
    double? amnioticFluidIndexCm,
    FetalPresentation? fetalPresentation,
    UterineToneState? uterineToneState,
    double? movementActivityLevel,
    String? clinicalStageNotes,
    bool? isProjectedForecast,
  }) {
    return FetalWombTwinSnapshot(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      recordedAt: recordedAt ?? this.recordedAt,
      gestationalWeeks: gestationalWeeks ?? this.gestationalWeeks,
      estimatedFetalWeightGrams:
          estimatedFetalWeightGrams ?? this.estimatedFetalWeightGrams,
      growthPercentile: growthPercentile ?? this.growthPercentile,
      biparietalDiameterMm: biparietalDiameterMm ?? this.biparietalDiameterMm,
      headCircumferenceMm: headCircumferenceMm ?? this.headCircumferenceMm,
      abdominalCircumferenceMm:
          abdominalCircumferenceMm ?? this.abdominalCircumferenceMm,
      femurLengthMm: femurLengthMm ?? this.femurLengthMm,
      fetalHeartRateBpm: fetalHeartRateBpm ?? this.fetalHeartRateBpm,
      placentalPerfusionScore:
          placentalPerfusionScore ?? this.placentalPerfusionScore,
      amnioticFluidIndexCm: amnioticFluidIndexCm ?? this.amnioticFluidIndexCm,
      fetalPresentation: fetalPresentation ?? this.fetalPresentation,
      uterineToneState: uterineToneState ?? this.uterineToneState,
      movementActivityLevel:
          movementActivityLevel ?? this.movementActivityLevel,
      clinicalStageNotes: clinicalStageNotes ?? this.clinicalStageNotes,
      isProjectedForecast: isProjectedForecast ?? this.isProjectedForecast,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patient_id': patientId,
        'recorded_at': recordedAt.toUtc().toIso8601String(),
        'gestational_weeks': gestationalWeeks,
        'estimated_fetal_weight_grams': estimatedFetalWeightGrams,
        'growth_percentile': growthPercentile,
        'biparietal_diameter_mm': biparietalDiameterMm,
        'head_circumference_mm': headCircumferenceMm,
        'abdominal_circumference_mm': abdominalCircumferenceMm,
        'femur_length_mm': femurLengthMm,
        'fetal_heart_rate_bpm': fetalHeartRateBpm,
        'placental_perfusion_score': placentalPerfusionScore,
        'amniotic_fluid_index_cm': amnioticFluidIndexCm,
        'fetal_presentation': fetalPresentation.dbValue,
        'uterine_tone_state': uterineToneState.dbValue,
        'movement_activity_level': movementActivityLevel,
        'clinical_stage_notes': clinicalStageNotes,
        'is_projected_forecast': isProjectedForecast,
      };

  factory FetalWombTwinSnapshot.fromJson(Map<String, dynamic> json) {
    return FetalWombTwinSnapshot(
      id: json['id']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? '',
      recordedAt: DateTime.tryParse(json['recorded_at']?.toString() ?? '') ??
          DateTime.now().toUtc(),
      gestationalWeeks: (json['gestational_weeks'] as num?)?.toInt() ?? 28,
      estimatedFetalWeightGrams:
          (json['estimated_fetal_weight_grams'] as num?)?.toDouble() ?? 1100.0,
      growthPercentile: (json['growth_percentile'] as num?)?.toDouble() ?? 50.0,
      biparietalDiameterMm:
          (json['biparietal_diameter_mm'] as num?)?.toDouble() ?? 70.0,
      headCircumferenceMm:
          (json['head_circumference_mm'] as num?)?.toDouble() ?? 260.0,
      abdominalCircumferenceMm:
          (json['abdominal_circumference_mm'] as num?)?.toDouble() ?? 240.0,
      femurLengthMm: (json['femur_length_mm'] as num?)?.toDouble() ?? 53.0,
      fetalHeartRateBpm:
          (json['fetal_heart_rate_bpm'] as num?)?.toDouble() ?? 142.0,
      placentalPerfusionScore:
          (json['placental_perfusion_score'] as num?)?.toDouble() ?? 85.0,
      amnioticFluidIndexCm:
          (json['amniotic_fluid_index_cm'] as num?)?.toDouble() ?? 13.5,
      fetalPresentation:
          FetalPresentation.fromString(json['fetal_presentation']?.toString()),
      uterineToneState:
          UterineToneState.fromString(json['uterine_tone_state']?.toString()),
      movementActivityLevel:
          (json['movement_activity_level'] as num?)?.toDouble() ?? 72.0,
      clinicalStageNotes: json['clinical_stage_notes']?.toString() ?? '',
      isProjectedForecast: json['is_projected_forecast'] == true,
    );
  }

  @override
  List<Object?> get props => [
        id,
        patientId,
        recordedAt,
        gestationalWeeks,
        estimatedFetalWeightGrams,
        growthPercentile,
        biparietalDiameterMm,
        headCircumferenceMm,
        abdominalCircumferenceMm,
        femurLengthMm,
        fetalHeartRateBpm,
        placentalPerfusionScore,
        amnioticFluidIndexCm,
        fetalPresentation,
        uterineToneState,
        movementActivityLevel,
        clinicalStageNotes,
        isProjectedForecast,
      ];
}
