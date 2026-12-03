import 'package:equatable/equatable.dart';
import '../enums/risk_severity.dart';

/// Cross-app emergency alert packet shared across MedMesh BLE/NFC, Firebase RTDB,
/// Supabase `medmesh_alerts`, and the Doctor Desktop dashboard.
///
/// [riskScore] is strictly on a 0.0–100.0 scale.
class MedMeshEmergencyPacket extends Equatable {
  final String alertId;
  final String patientId;
  final String? recordedByUserId;
  final String? district;
  final String deviceId;
  final String alertType;
  final double riskScore; // 0.0 - 100.0
  final RiskSeverity severity;
  final String priorityTier; // P0, P1, P2, P3
  final double? systolicBp;
  final double? diastolicBp;
  final double? heartRate;
  final double? spo2;
  final double? temperature;
  final double? latitude;
  final double? longitude;
  final String notes;
  final bool acknowledged;
  final DateTime recordedAt;

  const MedMeshEmergencyPacket({
    required this.alertId,
    required this.patientId,
    this.recordedByUserId,
    this.district,
    required this.deviceId,
    required this.alertType,
    required this.riskScore,
    required this.severity,
    required this.priorityTier,
    this.systolicBp,
    this.diastolicBp,
    this.heartRate,
    this.spo2,
    this.temperature,
    this.latitude,
    this.longitude,
    required this.notes,
    this.acknowledged = false,
    required this.recordedAt,
  });

  factory MedMeshEmergencyPacket.fromJson(Map<String, dynamic> json) {
    final score = ((json['risk_score'] ?? 0) as num).toDouble().clamp(0.0, 100.0);
    final severity = json['severity'] != null
        ? RiskSeverity.fromString(json['severity'] as String?)
        : RiskSeverity.fromScore(score);
    return MedMeshEmergencyPacket(
      alertId: (json['alert_id'] ?? json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? '').toString(),
      recordedByUserId: json['recorded_by_user_id'] as String?,
      district: json['district'] as String?,
      deviceId: (json['device_id'] ?? '').toString(),
      alertType: (json['alert_type'] ?? 'MATERNAL_ALERT').toString(),
      riskScore: score,
      severity: severity,
      priorityTier: (json['priority_tier'] ?? severity.priorityTier).toString(),
      systolicBp: (json['systolic_bp'] as num?)?.toDouble(),
      diastolicBp: (json['diastolic_bp'] as num?)?.toDouble(),
      heartRate: (json['heart_rate'] as num?)?.toDouble(),
      spo2: (json['spo2'] as num?)?.toDouble(),
      temperature: (json['temperature'] as num?)?.toDouble(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      notes: (json['notes'] ?? '').toString(),
      acknowledged: json['acknowledged'] == true,
      recordedAt: DateTime.tryParse((json['recorded_at'] ?? '').toString()) ??
          DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() => {
        'alert_id': alertId,
        'patient_id': patientId,
        if (recordedByUserId != null) 'recorded_by_user_id': recordedByUserId,
        if (district != null) 'district': district,
        'device_id': deviceId,
        'alert_type': alertType,
        'risk_score': riskScore,
        'severity': severity.name,
        'priority_tier': priorityTier,
        if (systolicBp != null) 'systolic_bp': systolicBp,
        if (diastolicBp != null) 'diastolic_bp': diastolicBp,
        if (heartRate != null) 'heart_rate': heartRate,
        if (spo2 != null) 'spo2': spo2,
        if (temperature != null) 'temperature': temperature,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        'notes': notes,
        'acknowledged': acknowledged,
        'recorded_at': recordedAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [
        alertId,
        patientId,
        recordedByUserId,
        district,
        deviceId,
        alertType,
        riskScore,
        severity,
        priorityTier,
        systolicBp,
        diastolicBp,
        heartRate,
        spo2,
        temperature,
        latitude,
        longitude,
        notes,
        acknowledged,
        recordedAt,
      ];
}
