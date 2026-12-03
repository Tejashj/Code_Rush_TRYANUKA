import 'package:equatable/equatable.dart';

/// A single time-horizon point on the 72-hour Digital Twin risk trajectory.
class DigitalTwinTrajectoryPoint extends Equatable {
  final int hoursAhead; // 0, 12, 24, 36, 48, 60, 72
  final double preeclampsiaRisk; // 0.0 - 100.0
  final double pretermRisk; // 0.0 - 100.0

  const DigitalTwinTrajectoryPoint({
    required this.hoursAhead,
    required this.preeclampsiaRisk,
    required this.pretermRisk,
  });

  factory DigitalTwinTrajectoryPoint.fromJson(Map<String, dynamic> json) {
    return DigitalTwinTrajectoryPoint(
      hoursAhead: ((json['hours_ahead'] ?? json['hoursAhead'] ?? 0) as num).toInt(),
      preeclampsiaRisk: ((json['preeclampsia_risk'] ?? json['preeclampsiaRisk'] ?? 0) as num)
          .toDouble()
          .clamp(0.0, 100.0),
      pretermRisk: ((json['preterm_risk'] ?? json['pretermRisk'] ?? 0) as num)
          .toDouble()
          .clamp(0.0, 100.0),
    );
  }

  Map<String, dynamic> toJson() => {
        'hours_ahead': hoursAhead,
        'preeclampsia_risk': preeclampsiaRisk,
        'preterm_risk': pretermRisk,
      };

  @override
  List<Object?> get props => [hoursAhead, preeclampsiaRisk, pretermRisk];
}

/// Cross-app Multimodal Maternal-Fetal Digital Twin forecast record.
///
/// Combines vitals, personal rolling BP baseline drift, HR anomaly signals,
/// subjective symptoms, and EPDS mental health score into 72-hour forecasts.
class DigitalTwinForecast extends Equatable {
  final String id;
  final String patientId;
  final String? recordedByUserId;
  final DateTime computedAt;
  final double preeclampsiaRisk72h; // 0.0 - 100.0
  final double pretermRisk72h; // 0.0 - 100.0
  final double personalBpBaselineSystolic;
  final double personalBpBaselineDiastolic;
  final double bpDriftDelta;
  final int activeModalityCount;
  final int totalModalityCount;
  final List<String> contributingFactors;
  final List<DigitalTwinTrajectoryPoint> trajectoryPoints;

  const DigitalTwinForecast({
    this.id = '',
    required this.patientId,
    this.recordedByUserId,
    required this.computedAt,
    required this.preeclampsiaRisk72h,
    required this.pretermRisk72h,
    required this.personalBpBaselineSystolic,
    required this.personalBpBaselineDiastolic,
    required this.bpDriftDelta,
    required this.activeModalityCount,
    this.totalModalityCount = 6,
    required this.contributingFactors,
    required this.trajectoryPoints,
  });

  double get peakRisk72h =>
      preeclampsiaRisk72h >= pretermRisk72h ? preeclampsiaRisk72h : pretermRisk72h;

  factory DigitalTwinForecast.fromJson(Map<String, dynamic> json) {
    final rawFactors = json['contributing_factors'] ?? json['contributingFactors'];
    final factors = rawFactors is List
        ? rawFactors.map((e) => e.toString()).toList()
        : const <String>[];

    final rawTrajectory = json['trajectory_points'] ?? json['trajectoryPoints'];
    final trajectory = rawTrajectory is List
        ? rawTrajectory
            .whereType<Map>()
            .map((e) => DigitalTwinTrajectoryPoint.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const <DigitalTwinTrajectoryPoint>[];

    return DigitalTwinForecast(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      recordedByUserId: (json['recorded_by_user_id'] ?? json['recordedByUserId']) as String?,
      computedAt: DateTime.tryParse((json['computed_at'] ?? json['computedAt'] ?? '').toString()) ??
          DateTime.now().toUtc(),
      preeclampsiaRisk72h:
          ((json['preeclampsia_risk_72h'] ?? json['preeclampsiaRisk72h'] ?? 0) as num)
              .toDouble()
              .clamp(0.0, 100.0),
      pretermRisk72h: ((json['preterm_risk_72h'] ?? json['pretermRisk72h'] ?? 0) as num)
          .toDouble()
          .clamp(0.0, 100.0),
      personalBpBaselineSystolic: ((json['personal_bp_baseline_systolic'] ??
                  json['personalBpBaselineSystolic'] ??
                  115.0) as num)
          .toDouble(),
      personalBpBaselineDiastolic: ((json['personal_bp_baseline_diastolic'] ??
                  json['personalBpBaselineDiastolic'] ??
                  75.0) as num)
          .toDouble(),
      bpDriftDelta:
          ((json['bp_drift_delta'] ?? json['bpDriftDelta'] ?? 0.0) as num).toDouble(),
      activeModalityCount:
          ((json['active_modality_count'] ?? json['activeModalityCount'] ?? 0) as num).toInt(),
      totalModalityCount:
          ((json['total_modality_count'] ?? json['totalModalityCount'] ?? 6) as num).toInt(),
      contributingFactors: factors,
      trajectoryPoints: trajectory,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'patient_id': patientId,
        if (recordedByUserId != null) 'recorded_by_user_id': recordedByUserId,
        'computed_at': computedAt.toIso8601String(),
        'preeclampsia_risk_72h': preeclampsiaRisk72h,
        'preterm_risk_72h': pretermRisk72h,
        'personal_bp_baseline_systolic': personalBpBaselineSystolic,
        'personal_bp_baseline_diastolic': personalBpBaselineDiastolic,
        'bp_drift_delta': bpDriftDelta,
        'active_modality_count': activeModalityCount,
        'total_modality_count': totalModalityCount,
        'contributing_factors': contributingFactors,
        'trajectory_points': trajectoryPoints.map((e) => e.toJson()).toList(),
      };

  @override
  List<Object?> get props => [
        id,
        patientId,
        recordedByUserId,
        computedAt,
        preeclampsiaRisk72h,
        pretermRisk72h,
        personalBpBaselineSystolic,
        personalBpBaselineDiastolic,
        bpDriftDelta,
        activeModalityCount,
        totalModalityCount,
        contributingFactors,
        trajectoryPoints,
      ];
}
