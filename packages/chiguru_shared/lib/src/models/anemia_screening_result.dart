import 'package:equatable/equatable.dart';

enum AnemiaCaptureSite {
  conjunctiva,
  nailbed;

  static AnemiaCaptureSite fromString(String? value) {
    return AnemiaCaptureSite.values.firstWhere(
      (e) => e.name.toLowerCase() == (value ?? '').toLowerCase(),
      orElse: () => AnemiaCaptureSite.conjunctiva,
    );
  }
}

enum AnemiaTier {
  normal,
  mild,
  moderate,
  severe;

  /// WHO maternal pregnancy hemoglobin thresholds (g/dL).
  static AnemiaTier fromHb(double hbGdl) {
    if (hbGdl < 7.0) return AnemiaTier.severe;
    if (hbGdl < 10.0) return AnemiaTier.moderate;
    if (hbGdl < 11.0) return AnemiaTier.mild;
    return AnemiaTier.normal;
  }

  static AnemiaTier fromString(String? value) {
    return AnemiaTier.values.firstWhere(
      (e) => e.name.toLowerCase() == (value ?? '').toLowerCase(),
      orElse: () => AnemiaTier.normal,
    );
  }
}

/// Non-invasive conjunctiva/nailbed anemia screening result.
class AnemiaScreeningResult extends Equatable {
  final String id;
  final String patientId;
  final String? recordedByUserId;
  final DateTime scannedAt;
  final AnemiaCaptureSite captureSite;
  final double estimatedHbGdl;
  final AnemiaTier anemiaTier;
  final double confidenceScore; // 0.0 - 1.0
  final bool whiteBalanceCalibrated;
  final bool needsIronSucroseReferral;

  const AnemiaScreeningResult({
    this.id = '',
    required this.patientId,
    this.recordedByUserId,
    required this.scannedAt,
    required this.captureSite,
    required this.estimatedHbGdl,
    required this.anemiaTier,
    required this.confidenceScore,
    required this.whiteBalanceCalibrated,
    required this.needsIronSucroseReferral,
  });

  factory AnemiaScreeningResult.fromJson(Map<String, dynamic> json) {
    final hb = ((json['estimated_hb_gdl'] ?? json['estimatedHbGdl'] ?? 11.5) as num)
        .toDouble();
    final tier = json['anemia_tier'] != null || json['anemiaTier'] != null
        ? AnemiaTier.fromString(
            (json['anemia_tier'] ?? json['anemiaTier']) as String?,
          )
        : AnemiaTier.fromHb(hb);

    return AnemiaScreeningResult(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      recordedByUserId:
          (json['recorded_by_user_id'] ?? json['recordedByUserId']) as String?,
      scannedAt: DateTime.tryParse(
            (json['scanned_at'] ?? json['scannedAt'] ?? '').toString(),
          ) ??
          DateTime.now().toUtc(),
      captureSite: AnemiaCaptureSite.fromString(
        (json['capture_site'] ?? json['captureSite']) as String?,
      ),
      estimatedHbGdl: hb,
      anemiaTier: tier,
      confidenceScore:
          ((json['confidence_score'] ?? json['confidenceScore'] ?? 0.85) as num)
              .toDouble()
              .clamp(0.0, 1.0),
      whiteBalanceCalibrated: json['white_balance_calibrated'] == true ||
          json['whiteBalanceCalibrated'] == true,
      needsIronSucroseReferral: json['needs_iron_sucrose_referral'] == true ||
          json['needsIronSucroseReferral'] == true ||
          hb < 9.0,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'patient_id': patientId,
        if (recordedByUserId != null) 'recorded_by_user_id': recordedByUserId,
        'scanned_at': scannedAt.toIso8601String(),
        'capture_site': captureSite.name,
        'estimated_hb_gdl': estimatedHbGdl,
        'anemia_tier': anemiaTier.name,
        'confidence_score': confidenceScore,
        'white_balance_calibrated': whiteBalanceCalibrated,
        'needs_iron_sucrose_referral': needsIronSucroseReferral,
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        recordedByUserId,
        scannedAt,
        captureSite,
        estimatedHbGdl,
        anemiaTier,
        confidenceScore,
        whiteBalanceCalibrated,
        needsIronSucroseReferral,
      ];
}
