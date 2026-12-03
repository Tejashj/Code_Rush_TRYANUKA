/// Standardized clinical risk severity across all ML models, subjective tools,
/// and MedMesh/Firebase/Supabase alerts.
///
/// Always maps from a strict 0.0–100.0 risk score (unless overridden by clinical flags).
enum RiskSeverity {
  low,
  moderate,
  high,
  critical;

  /// Derives [RiskSeverity] from a normalized 0.0–100.0 score.
  static RiskSeverity fromScore(double score0To100) {
    final clamped = score0To100.clamp(0.0, 100.0);
    if (clamped >= 80.0) return RiskSeverity.critical;
    if (clamped >= 50.0) return RiskSeverity.high;
    if (clamped >= 25.0) return RiskSeverity.moderate;
    return RiskSeverity.low;
  }

  String get displayLabel => switch (this) {
        RiskSeverity.low => 'LOW RISK',
        RiskSeverity.moderate => 'MODERATE RISK',
        RiskSeverity.high => 'HIGH RISK',
        RiskSeverity.critical => 'CRITICAL RISK',
      };

  /// Priority tag for emergency routing (P0 = immediate SOS/critical).
  String get priorityTier => switch (this) {
        RiskSeverity.critical => 'P0',
        RiskSeverity.high => 'P1',
        RiskSeverity.moderate => 'P2',
        RiskSeverity.low => 'P3',
      };

  static RiskSeverity fromString(String? value) {
    return RiskSeverity.values.firstWhere(
      (e) => e.name.toLowerCase() == (value ?? '').toLowerCase(),
      orElse: () => RiskSeverity.low,
    );
  }
}
