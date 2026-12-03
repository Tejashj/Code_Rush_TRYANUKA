import 'package:equatable/equatable.dart';

enum LochiaStage {
  rubra('rubra', 'Lochia Rubra'),
  serosa('serosa', 'Lochia Serosa'),
  alba('alba', 'Lochia Alba'),
  hemorrhagic('hemorrhagic', 'Hemorrhagic'),
  septicOdorFlag('septic_odor_flag', 'Septic Odor Flag');

  final String wireValue;
  final String displayLabel;
  const LochiaStage(this.wireValue, this.displayLabel);

  static LochiaStage fromString(String? value) {
    final v = (value ?? '').trim().toLowerCase();
    for (final stage in LochiaStage.values) {
      if (stage.wireValue == v || stage.name.toLowerCase() == v) {
        return stage;
      }
    }
    return LochiaStage.rubra;
  }
}

/// Quantitative postpartum gravimetric / pad-calibrated blood loss log.
class BloodLossGravimetricLog extends Equatable {
  final String id;
  final String patientId;
  final String? recordedByUserId;
  final DateTime capturedAt;
  final double estimatedVolumeMl;
  final double cumulative24hMl;
  final LochiaStage lochiaStage;
  final bool referenceCalibrated;
  final bool pphAlertTriggered;

  const BloodLossGravimetricLog({
    this.id = '',
    required this.patientId,
    this.recordedByUserId,
    required this.capturedAt,
    required this.estimatedVolumeMl,
    required this.cumulative24hMl,
    required this.lochiaStage,
    required this.referenceCalibrated,
    required this.pphAlertTriggered,
  });

  factory BloodLossGravimetricLog.fromJson(Map<String, dynamic> json) {
    final cumMl = ((json['cumulative_24h_ml'] ??
                json['cumulative24hMl'] ??
                json['estimated_volume_ml'] ??
                0) as num)
        .toDouble();
    return BloodLossGravimetricLog(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      recordedByUserId:
          (json['recorded_by_user_id'] ?? json['recordedByUserId']) as String?,
      capturedAt: DateTime.tryParse(
            (json['captured_at'] ?? json['capturedAt'] ?? '').toString(),
          ) ??
          DateTime.now().toUtc(),
      estimatedVolumeMl:
          ((json['estimated_volume_ml'] ?? json['estimatedVolumeMl'] ?? 0) as num)
              .toDouble(),
      cumulative24hMl: cumMl,
      lochiaStage: LochiaStage.fromString(
        (json['lochia_stage'] ?? json['lochiaStage']) as String?,
      ),
      referenceCalibrated: json['reference_calibrated'] == true ||
          json['referenceCalibrated'] == true,
      pphAlertTriggered: json['pph_alert_triggered'] == true ||
          json['pphAlertTriggered'] == true ||
          cumMl >= 500.0,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'patient_id': patientId,
        if (recordedByUserId != null) 'recorded_by_user_id': recordedByUserId,
        'captured_at': capturedAt.toIso8601String(),
        'estimated_volume_ml': estimatedVolumeMl,
        'cumulative_24h_ml': cumulative24hMl,
        'lochia_stage': lochiaStage.wireValue,
        'reference_calibrated': referenceCalibrated,
        'pph_alert_triggered': pphAlertTriggered,
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        recordedByUserId,
        capturedAt,
        estimatedVolumeMl,
        cumulative24hMl,
        lochiaStage,
        referenceCalibrated,
        pphAlertTriggered,
      ];
}
