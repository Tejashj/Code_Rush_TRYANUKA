import 'package:equatable/equatable.dart';

/// Smartphone rear-camera finger-PPG vitals fallback reading.
class CameraPpgReading extends Equatable {
  final String id;
  final String patientId;
  final String? recordedByUserId;
  final DateTime recordedAt;
  final double heartRateBpm;
  final double hrvRmssdMs;
  final double estimatedSpo2;
  final double estimatedSystolicBp;
  final double estimatedDiastolicBp;
  final double signalQualityIndex; // 0.0 - 1.0
  final List<double> waveformSamples;

  const CameraPpgReading({
    this.id = '',
    required this.patientId,
    this.recordedByUserId,
    required this.recordedAt,
    required this.heartRateBpm,
    required this.hrvRmssdMs,
    required this.estimatedSpo2,
    required this.estimatedSystolicBp,
    required this.estimatedDiastolicBp,
    required this.signalQualityIndex,
    required this.waveformSamples,
  });

  factory CameraPpgReading.fromJson(Map<String, dynamic> json) {
    final rawSamples = json['waveform_samples'] ?? json['waveformSamples'];
    final samples = rawSamples is List
        ? rawSamples.map((e) => (e as num).toDouble()).toList()
        : const <double>[];

    return CameraPpgReading(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      recordedByUserId:
          (json['recorded_by_user_id'] ?? json['recordedByUserId']) as String?,
      recordedAt: DateTime.tryParse(
            (json['recorded_at'] ?? json['recordedAt'] ?? '').toString(),
          ) ??
          DateTime.now().toUtc(),
      heartRateBpm:
          ((json['heart_rate_bpm'] ?? json['heartRateBpm'] ?? 78) as num)
              .toDouble(),
      hrvRmssdMs:
          ((json['hrv_rmssd_ms'] ?? json['hrvRmssdMs'] ?? 32) as num).toDouble(),
      estimatedSpo2:
          ((json['estimated_spo2'] ?? json['estimatedSpo2'] ?? 98) as num)
              .toDouble(),
      estimatedSystolicBp: ((json['estimated_systolic_bp'] ??
                  json['estimatedSystolicBp'] ??
                  118) as num)
          .toDouble(),
      estimatedDiastolicBp: ((json['estimated_diastolic_bp'] ??
                  json['estimatedDiastolicBp'] ??
                  76) as num)
          .toDouble(),
      signalQualityIndex: ((json['signal_quality_index'] ??
                  json['signalQualityIndex'] ??
                  0.8) as num)
          .toDouble()
          .clamp(0.0, 1.0),
      waveformSamples: samples,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'patient_id': patientId,
        if (recordedByUserId != null) 'recorded_by_user_id': recordedByUserId,
        'recorded_at': recordedAt.toIso8601String(),
        'heart_rate_bpm': heartRateBpm,
        'hrv_rmssd_ms': hrvRmssdMs,
        'estimated_spo2': estimatedSpo2,
        'estimated_systolic_bp': estimatedSystolicBp,
        'estimated_diastolic_bp': estimatedDiastolicBp,
        'signal_quality_index': signalQualityIndex,
        'waveform_samples': waveformSamples,
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        recordedByUserId,
        recordedAt,
        heartRateBpm,
        hrvRmssdMs,
        estimatedSpo2,
        estimatedSystolicBp,
        estimatedDiastolicBp,
        signalQualityIndex,
        waveformSamples,
      ];
}
