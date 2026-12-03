import 'package:equatable/equatable.dart';

enum GdmRiskTier {
  normal('normal', 'Normal Glycemic Control'),
  borderlineDietControl(
    'borderline_diet_control',
    'Borderline • MNT Diet Control',
  ),
  gdmInsulinReview(
    'gdm_insulin_review',
    'GDM • Metformin / Insulin Review',
  );

  final String wireValue;
  final String displayLabel;
  const GdmRiskTier(this.wireValue, this.displayLabel);

  static GdmRiskTier fromString(String? value) {
    final v = (value ?? '').trim().toLowerCase();
    for (final item in GdmRiskTier.values) {
      if (item.wireValue == v || item.name.toLowerCase() == v) {
        return item;
      }
    }
    return GdmRiskTier.normal;
  }
}

/// Gestational Diabetes Mellitus (GDM) & Thyroid metabolic monitoring log.
class MetabolicGlycemicLog extends Equatable {
  final String id;
  final String patientId;
  final String? recordedByUserId;
  final DateTime recordedAt;
  final double fastingGlucoseMgDl;
  final double postprandial1hMgDl;
  final double postprandial2hMgDl;
  final bool ogtt75gFlag;
  final double tshMiuL;
  final GdmRiskTier gdmRiskTier;
  final double dietaryAdherenceScore; // 0.0 - 100.0

  const MetabolicGlycemicLog({
    this.id = '',
    required this.patientId,
    this.recordedByUserId,
    required this.recordedAt,
    required this.fastingGlucoseMgDl,
    required this.postprandial1hMgDl,
    required this.postprandial2hMgDl,
    required this.ogtt75gFlag,
    required this.tshMiuL,
    required this.gdmRiskTier,
    required this.dietaryAdherenceScore,
  });

  factory MetabolicGlycemicLog.fromJson(Map<String, dynamic> json) {
    return MetabolicGlycemicLog(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      recordedByUserId:
          (json['recorded_by_user_id'] ?? json['recordedByUserId']) as String?,
      recordedAt: DateTime.tryParse(
            (json['recorded_at'] ?? json['recordedAt'] ?? '').toString(),
          ) ??
          DateTime.now().toUtc(),
      fastingGlucoseMgDl: ((json['fasting_glucose_mg_dl'] ??
                  json['fastingGlucoseMgDl'] ??
                  88) as num)
              .toDouble(),
      postprandial1hMgDl: ((json['postprandial_1h_mg_dl'] ??
                  json['postprandial1hMgDl'] ??
                  132) as num)
              .toDouble(),
      postprandial2hMgDl: ((json['postprandial_2h_mg_dl'] ??
                  json['postprandial2hMgDl'] ??
                  112) as num)
              .toDouble(),
      ogtt75gFlag: json['ogtt_75g_flag'] == true || json['ogtt75gFlag'] == true,
      tshMiuL: ((json['tsh_miu_l'] ?? json['tshMiuL'] ?? 2.1) as num).toDouble(),
      gdmRiskTier: GdmRiskTier.fromString(
        (json['gdm_risk_tier'] ?? json['gdmRiskTier']) as String?,
      ),
      dietaryAdherenceScore: ((json['dietary_adherence_score'] ??
                  json['dietaryAdherenceScore'] ??
                  85.0) as num)
              .toDouble()
              .clamp(0.0, 100.0),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'patient_id': patientId,
        if (recordedByUserId != null) 'recorded_by_user_id': recordedByUserId,
        'recorded_at': recordedAt.toIso8601String(),
        'fasting_glucose_mg_dl': fastingGlucoseMgDl,
        'postprandial_1h_mg_dl': postprandial1hMgDl,
        'postprandial_2h_mg_dl': postprandial2hMgDl,
        'ogtt_75g_flag': ogtt75gFlag,
        'tsh_miu_l': tshMiuL,
        'gdm_risk_tier': gdmRiskTier.wireValue,
        'dietary_adherence_score': dietaryAdherenceScore,
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        recordedByUserId,
        recordedAt,
        fastingGlucoseMgDl,
        postprandial1hMgDl,
        postprandial2hMgDl,
        ogtt75gFlag,
        tshMiuL,
        gdmRiskTier,
        dietaryAdherenceScore,
      ];
}
