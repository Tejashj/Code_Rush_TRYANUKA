import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:equatable/equatable.dart';

/// Read-only consumer model for Teammate 1's external `services/hr_anomaly_agent/`
/// microservice table (`hr_anomaly_alerts`).
class HrAnomalyAlert extends Equatable {
  final String id;
  final String patientId;
  final double heartRateBpm;
  final double baselineHrBpm;
  final double zScore;
  final String anomalyType;
  final String trendDirection;
  final double anomalyScore;
  final String patternType;
  final String explanation;
  final RiskSeverity severity;
  final String summary;
  final bool acknowledged;
  final DateTime recordedAt;

  const HrAnomalyAlert({
    required this.id,
    required this.patientId,
    required this.heartRateBpm,
    required this.baselineHrBpm,
    required this.zScore,
    required this.anomalyType,
    this.trendDirection = 'rising',
    this.anomalyScore = 0.0,
    String? patternType,
    String? explanation,
    required this.severity,
    required this.summary,
    this.acknowledged = false,
    required this.recordedAt,
  })  : patternType = patternType ?? anomalyType,
        explanation = explanation ?? summary;

  double get deltaBpm => heartRateBpm - baselineHrBpm;
  double get currentBpm => heartRateBpm;
  double get baselineBpm7d => baselineHrBpm;

  factory HrAnomalyAlert.fromJson(Map<String, dynamic> json) {
    final hr = ((json['current_bpm'] ??
                json['heart_rate_bpm'] ??
                json['heart_rate'] ??
                json['heartRate'] ??
                0) as num)
        .toDouble();
    final base = ((json['baseline_bpm_7d'] ??
                json['baseline_hr_bpm'] ??
                json['baseline_hr'] ??
                json['baselineHr'] ??
                78) as num)
        .toDouble();
    final z = ((json['z_score'] ?? json['zScore'] ?? 0) as num).toDouble();
    final pattern = (json['pattern_type'] ??
            json['anomaly_type'] ??
            json['anomalyType'] ??
            'HR_SPIKE')
        .toString();
    final summaryText = (json['explanation'] ??
            json['summary'] ??
            json['notes'] ??
            'HR ${hr.round()} bpm vs ${base.round()} bpm baseline (Z=${z.toStringAsFixed(1)})')
        .toString();
    final rawScore = json['anomaly_score'];
    final score = rawScore is num
        ? rawScore.toDouble()
        : (z.abs() / 4.0).clamp(0.0, 1.0);
    final trend = (json['trend_direction'] ??
            ((hr - base) >= 0 ? 'rising' : 'falling'))
        .toString();

    return HrAnomalyAlert(
      id: (json['id'] ?? '').toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      heartRateBpm: hr,
      baselineHrBpm: base,
      zScore: z,
      anomalyType: pattern,
      trendDirection: trend,
      anomalyScore: score,
      patternType: pattern,
      explanation: summaryText,
      severity: RiskSeverity.fromString(
        (json['severity'] ?? json['risk_severity']) as String?,
      ),
      summary: summaryText,
      acknowledged: json['acknowledged'] == true,
      recordedAt: DateTime.tryParse(
            (json['recorded_at'] ?? json['created_at'] ?? '').toString(),
          ) ??
          DateTime.now().toUtc(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        patientId,
        heartRateBpm,
        baselineHrBpm,
        zScore,
        anomalyType,
        trendDirection,
        anomalyScore,
        patternType,
        explanation,
        severity,
        summary,
        acknowledged,
        recordedAt,
      ];
}
