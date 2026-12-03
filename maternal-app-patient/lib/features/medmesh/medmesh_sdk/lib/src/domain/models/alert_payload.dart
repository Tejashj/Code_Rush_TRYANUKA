import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import '../enums/message_priority.dart';

/// The structured plaintext payload BEFORE encryption.
/// This is what the patient device constructs and then encrypts.
/// Relay devices NEVER see this structure — only doctors can decrypt it.
///
/// Medical privacy: All sensitive fields are encrypted. Relay sees only
/// the containing [MeshMessage.encryptedPayload] binary blob.
class AlertPayload extends Equatable {
  /// Unique alert ID (matches the containing MeshMessage.id)
  final String alertId;

  /// Anonymized patient session ID (not the patient's name or ID)
  final String patientSessionId;

  /// Risk assessment level from the AI model (0.0 - 1.0)
  final double riskScore;

  /// Human-readable risk category (e.g., "CRITICAL - Pre-eclampsia risk")
  final String riskCategory;

  /// Systolic blood pressure in mmHg
  final double? systolicBp;

  /// Diastolic blood pressure in mmHg
  final double? diastolicBp;

  /// Heart rate in BPM
  final double? heartRate;

  /// SpO2 percentage
  final double? spo2;

  /// Body temperature in Celsius
  final double? temperature;

  /// Fetal movement count in last hour (if available)
  final int? fetalMovements;

  /// Priority level (echoed here for doctor display context)
  final MessagePriority priority;

  /// UTC timestamp when vitals were recorded
  final DateTime recordedAt;

  /// AI model version that generated this alert
  final String modelVersion;

  /// Optional: additional context notes from the AI
  final String? notes;

  const AlertPayload({
    required this.alertId,
    required this.patientSessionId,
    required this.riskScore,
    required this.riskCategory,
    required this.priority,
    required this.recordedAt,
    required this.modelVersion,
    this.systolicBp,
    this.diastolicBp,
    this.heartRate,
    this.spo2,
    this.temperature,
    this.fetalMovements,
    this.notes,
  });

  /// Serializes this payload to a JSON-compatible map for encryption
  Map<String, dynamic> toJson() => {
        'alertId': alertId,
        'patientSessionId': patientSessionId,
        'riskScore': riskScore,
        'riskCategory': riskCategory,
        'priority': priority.name,
        'recordedAt': recordedAt.toIso8601String(),
        'modelVersion': modelVersion,
        if (systolicBp != null) 'systolicBp': systolicBp,
        if (diastolicBp != null) 'diastolicBp': diastolicBp,
        if (heartRate != null) 'heartRate': heartRate,
        if (spo2 != null) 'spo2': spo2,
        if (temperature != null) 'temperature': temperature,
        if (fetalMovements != null) 'fetalMovements': fetalMovements,
        if (notes != null) 'notes': notes,
      };

  factory AlertPayload.fromJson(Map<String, dynamic> json) => AlertPayload(
        alertId: json['alertId'] as String,
        patientSessionId: json['patientSessionId'] as String,
        riskScore: (json['riskScore'] as num).toDouble(),
        riskCategory: json['riskCategory'] as String,
        priority: MessagePriority.values.byName(json['priority'] as String),
        recordedAt: DateTime.parse(json['recordedAt'] as String),
        modelVersion: json['modelVersion'] as String,
        systolicBp: (json['systolicBp'] as num?)?.toDouble(),
        diastolicBp: (json['diastolicBp'] as num?)?.toDouble(),
        heartRate: (json['heartRate'] as num?)?.toDouble(),
        spo2: (json['spo2'] as num?)?.toDouble(),
        temperature: (json['temperature'] as num?)?.toDouble(),
        fetalMovements: json['fetalMovements'] as int?,
        notes: json['notes'] as String?,
      );

  @override
  List<Object?> get props => [alertId, patientSessionId, recordedAt];

  @override
  String toString() =>
      'AlertPayload(id: $alertId, risk: ${riskScore.toStringAsFixed(2)}, '
      'priority: $priority, at: $recordedAt)';
}
