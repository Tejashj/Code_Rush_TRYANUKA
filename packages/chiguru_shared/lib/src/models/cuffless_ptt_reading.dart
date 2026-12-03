import 'package:equatable/equatable.dart';

/// Beat-to-beat Pulse Transit Time (PTT) and arterial stiffness reading.
class CufflessPttReading extends Equatable {
  final String id;
  final String patientId;
  final String? recordedByUserId;
  final DateTime recordedAt;
  final double pttMilliseconds;
  final double pulseWaveVelocityMs;
  final double estimatedSystolicBp;
  final double estimatedDiastolicBp;
  final double arterialStiffnessIndex;
  final String calibrationSource; // e.g., 'oscillometric_cuff', 'baseline_init'

  const CufflessPttReading({
    this.id = '',
    required this.patientId,
    this.recordedByUserId,
    required this.recordedAt,
    required this.pttMilliseconds,
    required this.pulseWaveVelocityMs,
    required this.estimatedSystolicBp,
    required this.estimatedDiastolicBp,
    required this.arterialStiffnessIndex,
    required this.calibrationSource,
  });

  factory CufflessPttReading.fromJson(Map<String, dynamic> json) {
    return CufflessPttReading(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      recordedByUserId:
          (json['recorded_by_user_id'] ?? json['recordedByUserId']) as String?,
      recordedAt: DateTime.tryParse(
            (json['recorded_at'] ?? json['recordedAt'] ?? '').toString(),
          ) ??
          DateTime.now().toUtc(),
      pttMilliseconds:
          ((json['ptt_milliseconds'] ?? json['pttMilliseconds'] ?? 220) as num)
              .toDouble(),
      pulseWaveVelocityMs: ((json['pulse_wave_velocity_ms'] ??
                  json['pulseWaveVelocityMs'] ??
                  6.2) as num)
              .toDouble(),
      estimatedSystolicBp: ((json['estimated_systolic_bp'] ??
                  json['estimatedSystolicBp'] ??
                  118) as num)
              .toDouble(),
      estimatedDiastolicBp: ((json['estimated_diastolic_bp'] ??
                  json['estimatedDiastolicBp'] ??
                  76) as num)
              .toDouble(),
      arterialStiffnessIndex: ((json['arterial_stiffness_index'] ??
                  json['arterialStiffnessIndex'] ??
                  1.0) as num)
              .toDouble(),
      calibrationSource: (json['calibration_source'] ??
              json['calibrationSource'] ??
              'oscillometric_cuff')
          .toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'patient_id': patientId,
        if (recordedByUserId != null) 'recorded_by_user_id': recordedByUserId,
        'recorded_at': recordedAt.toIso8601String(),
        'ptt_milliseconds': pttMilliseconds,
        'pulse_wave_velocity_ms': pulseWaveVelocityMs,
        'estimated_systolic_bp': estimatedSystolicBp,
        'estimated_diastolic_bp': estimatedDiastolicBp,
        'arterial_stiffness_index': arterialStiffnessIndex,
        'calibration_source': calibrationSource,
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        recordedByUserId,
        recordedAt,
        pttMilliseconds,
        pulseWaveVelocityMs,
        estimatedSystolicBp,
        estimatedDiastolicBp,
        arterialStiffnessIndex,
        calibrationSource,
      ];
}
