import 'package:equatable/equatable.dart';
import '../enums/risk_severity.dart';

/// 12-feature maternal & fetal vitals reading + normalized autoencoder risk assessment.
/// [riskScore] is strictly in [0.0, 100.0].
class VitalsReading extends Equatable {
  final String id;
  final String patientId;
  final String? recordedByUserId;
  final double gestationalWeek;
  final double systolicBp;
  final double diastolicBp;
  final double heartRate;
  final double spO2;
  final double temperature;
  final double respiratoryRate;
  final double bloodGlucose;
  final double hemoglobin;
  final double bodyWeight;
  final double fetalHeartRate;
  final double urineProtein; // 0-3 ordinal scale
  final double riskScore; // Strictly 0.0 - 100.0
  final double rawMse;
  final bool isAnomaly;
  final RiskSeverity severity;
  final String source; // 'manual', 'esp32_ws', 'ble_wearable'
  final DateTime recordedAt;

  const VitalsReading({
    required this.id,
    required this.patientId,
    this.recordedByUserId,
    required this.gestationalWeek,
    required this.systolicBp,
    required this.diastolicBp,
    required this.heartRate,
    required this.spO2,
    required this.temperature,
    required this.respiratoryRate,
    required this.bloodGlucose,
    required this.hemoglobin,
    required this.bodyWeight,
    required this.fetalHeartRate,
    required this.urineProtein,
    required this.riskScore,
    this.rawMse = 0.0,
    required this.isAnomaly,
    required this.severity,
    this.source = 'manual',
    required this.recordedAt,
  });

  List<double> toFeatureVector() => [
        gestationalWeek,
        systolicBp,
        diastolicBp,
        heartRate,
        spO2,
        temperature,
        respiratoryRate,
        bloodGlucose,
        hemoglobin,
        bodyWeight,
        fetalHeartRate,
        urineProtein,
      ];

  factory VitalsReading.fromJson(Map<String, dynamic> json) {
    final score = ((json['risk_score'] ?? 0) as num).toDouble().clamp(0.0, 100.0);
    return VitalsReading(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? '').toString(),
      recordedByUserId: json['recorded_by_user_id'] as String?,
      gestationalWeek: ((json['gestational_week'] ?? 28) as num).toDouble(),
      systolicBp: ((json['systolic_bp'] ?? 120) as num).toDouble(),
      diastolicBp: ((json['diastolic_bp'] ?? 80) as num).toDouble(),
      heartRate: ((json['heart_rate'] ?? 75) as num).toDouble(),
      spO2: ((json['spo2'] ?? 98) as num).toDouble(),
      temperature: ((json['temperature'] ?? 37.0) as num).toDouble(),
      respiratoryRate: ((json['respiratory_rate'] ?? 16) as num).toDouble(),
      bloodGlucose: ((json['blood_glucose'] ?? 90) as num).toDouble(),
      hemoglobin: ((json['hemoglobin'] ?? 12.0) as num).toDouble(),
      bodyWeight: ((json['body_weight'] ?? 65.0) as num).toDouble(),
      fetalHeartRate: ((json['fetal_heart_rate'] ?? 140) as num).toDouble(),
      urineProtein: ((json['urine_protein'] ?? 0) as num).toDouble(),
      riskScore: score,
      rawMse: ((json['raw_mse'] ?? 0) as num).toDouble(),
      isAnomaly: json['is_anomaly'] == true,
      severity: json['severity'] != null
          ? RiskSeverity.fromString(json['severity'] as String?)
          : RiskSeverity.fromScore(score),
      source: (json['source'] ?? 'manual').toString(),
      recordedAt: DateTime.tryParse((json['recorded_at'] ?? '').toString()) ??
          DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patient_id': patientId,
        if (recordedByUserId != null) 'recorded_by_user_id': recordedByUserId,
        'gestational_week': gestationalWeek,
        'systolic_bp': systolicBp,
        'diastolic_bp': diastolicBp,
        'heart_rate': heartRate,
        'spo2': spO2,
        'temperature': temperature,
        'respiratory_rate': respiratoryRate,
        'blood_glucose': bloodGlucose,
        'hemoglobin': hemoglobin,
        'body_weight': bodyWeight,
        'fetal_heart_rate': fetalHeartRate,
        'urine_protein': urineProtein,
        'risk_score': riskScore,
        'raw_mse': rawMse,
        'is_anomaly': isAnomaly,
        'severity': severity.name,
        'source': source,
        'recorded_at': recordedAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        recordedByUserId,
        gestationalWeek,
        systolicBp,
        diastolicBp,
        heartRate,
        spO2,
        temperature,
        respiratoryRate,
        bloodGlucose,
        hemoglobin,
        bodyWeight,
        fetalHeartRate,
        urineProtein,
        riskScore,
        rawMse,
        isAnomaly,
        severity,
        source,
        recordedAt,
      ];
}
