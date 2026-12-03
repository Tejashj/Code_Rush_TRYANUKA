import 'package:equatable/equatable.dart';

enum PphRiskTier {
  stable('stable', 'Stable'),
  earlyVasoconstriction('early_vasoconstriction', 'Early Vasoconstriction'),
  preCrashWarning('pre_crash_warning', 'Pre-Crash Warning'),
  criticalPph('critical_pph', 'Critical PPH');

  final String dbValue;
  final String displayLabel;
  const PphRiskTier(this.dbValue, this.displayLabel);

  bool get isUrgent =>
      this == PphRiskTier.preCrashWarning || this == PphRiskTier.criticalPph;

  static PphRiskTier fromString(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    return switch (normalized) {
      'critical_pph' || 'criticalpph' => PphRiskTier.criticalPph,
      'pre_crash_warning' || 'precrashwarning' => PphRiskTier.preCrashWarning,
      'early_vasoconstriction' || 'earlyvasoconstriction' =>
        PphRiskTier.earlyVasoconstriction,
      _ => PphRiskTier.stable,
    };
  }
}

/// Postpartum Hemorrhage (PPH) Compensatory Reserve early-warning assessment.
class PphShockAssessment extends Equatable {
  final String id;
  final String patientId;
  final String? recordedByUserId;
  final DateTime assessedAt;
  final double heartRateBpm;
  final double systolicBp;
  final double shockIndex; // HR / SBP
  final double ppgPerfusionIndex;
  final bool dicroticNotchPresent;
  final double compensatoryReserveScore; // 0.0 - 100.0
  final PphRiskTier riskTier;
  final int estimatedMinutesToDecompensation;

  const PphShockAssessment({
    this.id = '',
    required this.patientId,
    this.recordedByUserId,
    required this.assessedAt,
    required this.heartRateBpm,
    required this.systolicBp,
    required this.shockIndex,
    required this.ppgPerfusionIndex,
    required this.dicroticNotchPresent,
    required this.compensatoryReserveScore,
    required this.riskTier,
    required this.estimatedMinutesToDecompensation,
  });

  factory PphShockAssessment.fromJson(Map<String, dynamic> json) {
    final hr =
        ((json['heart_rate_bpm'] ?? json['heartRateBpm'] ?? 80) as num).toDouble();
    final sbp =
        ((json['systolic_bp'] ?? json['systolicBp'] ?? 118) as num).toDouble();
    final computedSi = sbp > 0 ? hr / sbp : 0.7;

    return PphShockAssessment(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      recordedByUserId:
          (json['recorded_by_user_id'] ?? json['recordedByUserId']) as String?,
      assessedAt: DateTime.tryParse(
            (json['assessed_at'] ?? json['assessedAt'] ?? '').toString(),
          ) ??
          DateTime.now().toUtc(),
      heartRateBpm: hr,
      systolicBp: sbp,
      shockIndex:
          ((json['shock_index'] ?? json['shockIndex'] ?? computedSi) as num)
              .toDouble(),
      ppgPerfusionIndex:
          ((json['ppg_perfusion_index'] ?? json['ppgPerfusionIndex'] ?? 1.5) as num)
              .toDouble(),
      dicroticNotchPresent: json['dicrotic_notch_present'] != false &&
          json['dicroticNotchPresent'] != false,
      compensatoryReserveScore: ((json['compensatory_reserve_score'] ??
                  json['compensatoryReserveScore'] ??
                  80) as num)
              .toDouble()
              .clamp(0.0, 100.0),
      riskTier: PphRiskTier.fromString(
        (json['risk_tier'] ?? json['riskTier']) as String?,
      ),
      estimatedMinutesToDecompensation:
          ((json['estimated_minutes_to_decompensation'] ??
                      json['estimatedMinutesToDecompensation'] ??
                      180) as num)
              .toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'patient_id': patientId,
        if (recordedByUserId != null) 'recorded_by_user_id': recordedByUserId,
        'assessed_at': assessedAt.toIso8601String(),
        'heart_rate_bpm': heartRateBpm,
        'systolic_bp': systolicBp,
        'shock_index': shockIndex,
        'ppg_perfusion_index': ppgPerfusionIndex,
        'dicrotic_notch_present': dicroticNotchPresent,
        'compensatory_reserve_score': compensatoryReserveScore,
        'risk_tier': riskTier.dbValue,
        'estimated_minutes_to_decompensation': estimatedMinutesToDecompensation,
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        recordedByUserId,
        assessedAt,
        heartRateBpm,
        systolicBp,
        shockIndex,
        ppgPerfusionIndex,
        dicroticNotchPresent,
        compensatoryReserveScore,
        riskTier,
        estimatedMinutesToDecompensation,
      ];
}
