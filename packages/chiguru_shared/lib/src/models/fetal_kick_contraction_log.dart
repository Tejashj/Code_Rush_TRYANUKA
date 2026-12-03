import 'package:equatable/equatable.dart';

enum LaborStageInference {
  quiescent,
  braxtonHicks('braxton_hicks'),
  prodromal,
  activeLabor('active_labor');

  final String dbValue;
  const LaborStageInference([String? customValue]) : dbValue = customValue ?? '';

  String get wireValue => dbValue.isEmpty ? name : dbValue;

  static LaborStageInference fromString(String? value) {
    final v = (value ?? '').toLowerCase();
    for (final item in LaborStageInference.values) {
      if (item.wireValue == v || item.name.toLowerCase() == v) {
        return item;
      }
    }
    return LaborStageInference.quiescent;
  }
}

/// Automated accelerometer fetal kick & uterine contraction session log.
class FetalKickContractionLog extends Equatable {
  final String id;
  final String patientId;
  final String? recordedByUserId;
  final DateTime sessionStart;
  final double durationMinutes;
  final int fetalKickCount;
  final int contractionCount;
  final double avgContractionIntervalSec;
  final double avgContractionDurationSec;
  final LaborStageInference laborStageInference;
  final bool reducedMovementAlert;

  const FetalKickContractionLog({
    this.id = '',
    required this.patientId,
    this.recordedByUserId,
    required this.sessionStart,
    required this.durationMinutes,
    required this.fetalKickCount,
    required this.contractionCount,
    required this.avgContractionIntervalSec,
    required this.avgContractionDurationSec,
    required this.laborStageInference,
    required this.reducedMovementAlert,
  });

  factory FetalKickContractionLog.fromJson(Map<String, dynamic> json) {
    return FetalKickContractionLog(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      recordedByUserId:
          (json['recorded_by_user_id'] ?? json['recordedByUserId']) as String?,
      sessionStart: DateTime.tryParse(
            (json['session_start'] ?? json['sessionStart'] ?? '').toString(),
          ) ??
          DateTime.now().toUtc(),
      durationMinutes:
          ((json['duration_minutes'] ?? json['durationMinutes'] ?? 0) as num)
              .toDouble(),
      fetalKickCount:
          ((json['fetal_kick_count'] ?? json['fetalKickCount'] ?? 0) as num)
              .toInt(),
      contractionCount:
          ((json['contraction_count'] ?? json['contractionCount'] ?? 0) as num)
              .toInt(),
      avgContractionIntervalSec: ((json['avg_contraction_interval_sec'] ??
                  json['avgContractionIntervalSec'] ??
                  0) as num)
              .toDouble(),
      avgContractionDurationSec: ((json['avg_contraction_duration_sec'] ??
                  json['avgContractionDurationSec'] ??
                  0) as num)
              .toDouble(),
      laborStageInference: LaborStageInference.fromString(
        (json['labor_stage_inference'] ?? json['laborStageInference'])
            as String?,
      ),
      reducedMovementAlert: json['reduced_movement_alert'] == true ||
          json['reducedMovementAlert'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'patient_id': patientId,
        if (recordedByUserId != null) 'recorded_by_user_id': recordedByUserId,
        'session_start': sessionStart.toIso8601String(),
        'duration_minutes': durationMinutes,
        'fetal_kick_count': fetalKickCount,
        'contraction_count': contractionCount,
        'avg_contraction_interval_sec': avgContractionIntervalSec,
        'avg_contraction_duration_sec': avgContractionDurationSec,
        'labor_stage_inference': laborStageInference.wireValue,
        'reduced_movement_alert': reducedMovementAlert,
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        recordedByUserId,
        sessionStart,
        durationMinutes,
        fetalKickCount,
        contractionCount,
        avgContractionIntervalSec,
        avgContractionDurationSec,
        laborStageInference,
        reducedMovementAlert,
      ];
}
