import 'package:equatable/equatable.dart';

enum PostnatalScreeningType {
  neonatalJaundice('neonatal_jaundice', 'Neonatal Jaundice'),
  csectionIncision('csection_incision', 'C-Section Incision');

  final String wireValue;
  final String displayLabel;
  const PostnatalScreeningType(this.wireValue, this.displayLabel);

  static PostnatalScreeningType fromString(String? value) {
    final v = (value ?? '').trim().toLowerCase();
    for (final item in PostnatalScreeningType.values) {
      if (item.wireValue == v || item.name.toLowerCase() == v) {
        return item;
      }
    }
    return PostnatalScreeningType.neonatalJaundice;
  }
}

enum JaundiceZone {
  none('none', 'None'),
  faceChest('face_chest', 'Face & Chest (Kramer I–II)'),
  palmsSolesCritical('palms_soles_critical', 'Palms & Soles Critical (Kramer V)');

  final String wireValue;
  final String displayLabel;
  const JaundiceZone(this.wireValue, this.displayLabel);

  static JaundiceZone fromString(String? value) {
    final v = (value ?? '').trim().toLowerCase();
    for (final item in JaundiceZone.values) {
      if (item.wireValue == v || item.name.toLowerCase() == v) {
        return item;
      }
    }
    return JaundiceZone.none;
  }
}

enum WoundStatus {
  cleanHealing('clean_healing', 'Clean Healing'),
  mildErythema('mild_erythema', 'Mild Erythema'),
  purulentExudate('purulent_exudate', 'Purulent Exudate'),
  dehiscenceRisk('dehiscence_risk', 'Dehiscence Risk');

  final String wireValue;
  final String displayLabel;
  const WoundStatus(this.wireValue, this.displayLabel);

  static WoundStatus fromString(String? value) {
    final v = (value ?? '').trim().toLowerCase();
    for (final item in WoundStatus.values) {
      if (item.wireValue == v || item.name.toLowerCase() == v) {
        return item;
      }
    }
    return WoundStatus.cleanHealing;
  }
}

/// Postnatal computer-vision screening for neonatal jaundice or C-section incision.
class PostnatalVisionScreening extends Equatable {
  final String id;
  final String patientId;
  final String? recordedByUserId;
  final DateTime scannedAt;
  final PostnatalScreeningType screeningType;
  final double? bilirubinMgDl;
  final JaundiceZone jaundiceZone;
  final WoundStatus woundStatus;
  final double confidenceScore;
  final bool urgentReferralRequired;

  const PostnatalVisionScreening({
    this.id = '',
    required this.patientId,
    this.recordedByUserId,
    required this.scannedAt,
    required this.screeningType,
    this.bilirubinMgDl,
    this.jaundiceZone = JaundiceZone.none,
    this.woundStatus = WoundStatus.cleanHealing,
    required this.confidenceScore,
    required this.urgentReferralRequired,
  });

  factory PostnatalVisionScreening.fromJson(Map<String, dynamic> json) {
    final bili = (json['bilirubin_mg_dl'] ?? json['bilirubinMgDl']) as num?;
    return PostnatalVisionScreening(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      recordedByUserId:
          (json['recorded_by_user_id'] ?? json['recordedByUserId']) as String?,
      scannedAt: DateTime.tryParse(
            (json['scanned_at'] ?? json['scannedAt'] ?? '').toString(),
          ) ??
          DateTime.now().toUtc(),
      screeningType: PostnatalScreeningType.fromString(
        (json['screening_type'] ?? json['screeningType']) as String?,
      ),
      bilirubinMgDl: bili?.toDouble(),
      jaundiceZone: JaundiceZone.fromString(
        (json['jaundice_zone'] ?? json['jaundiceZone']) as String?,
      ),
      woundStatus: WoundStatus.fromString(
        (json['wound_status'] ?? json['woundStatus']) as String?,
      ),
      confidenceScore:
          ((json['confidence_score'] ?? json['confidenceScore'] ?? 0.85) as num)
              .toDouble()
              .clamp(0.0, 1.0),
      urgentReferralRequired: json['urgent_referral_required'] == true ||
          json['urgentReferralRequired'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'patient_id': patientId,
        if (recordedByUserId != null) 'recorded_by_user_id': recordedByUserId,
        'scanned_at': scannedAt.toIso8601String(),
        'screening_type': screeningType.wireValue,
        if (bilirubinMgDl != null) 'bilirubin_mg_dl': bilirubinMgDl,
        'jaundice_zone': jaundiceZone.wireValue,
        'wound_status': woundStatus.wireValue,
        'confidence_score': confidenceScore,
        'urgent_referral_required': urgentReferralRequired,
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        recordedByUserId,
        scannedAt,
        screeningType,
        bilirubinMgDl,
        jaundiceZone,
        woundStatus,
        confidenceScore,
        urgentReferralRequired,
      ];
}
