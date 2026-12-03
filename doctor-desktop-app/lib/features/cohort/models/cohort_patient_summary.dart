import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:equatable/equatable.dart';

/// Master registry row combining a mother's [MaternalProfile], assigned ASHA/MO,
/// and latest telemetry + EPDS snapshot.
class CohortPatientSummary extends Equatable {
  final MaternalProfile profile;
  final String ashaWorkerName;
  final String doctorName;
  final VitalsReading? latestVitals;
  final EpdsRecord? latestEpds;
  final double latestRiskScore;
  final RiskSeverity riskSeverity;

  const CohortPatientSummary({
    required this.profile,
    required this.ashaWorkerName,
    required this.doctorName,
    this.latestVitals,
    this.latestEpds,
    required this.latestRiskScore,
    required this.riskSeverity,
  });

  String get phcCenter => profile.district ?? 'Thirthahalli PHC';
  int get gestationalWeek => profile.gestationalWeek ?? latestVitals?.gestationalWeek.round() ?? 0;

  String get formattedBp {
    final v = latestVitals;
    if (v == null) return '—';
    return '${v.systolicBp.round()}/${v.diastolicBp.round()}';
  }

  String get formattedSpo2 {
    final v = latestVitals;
    if (v == null) return '—';
    return '${v.spO2.toStringAsFixed(1)}%';
  }

  String get formattedHemoglobin {
    final v = latestVitals;
    if (v == null) return '—';
    return '${v.hemoglobin.toStringAsFixed(1)} g/dL';
  }

  @override
  List<Object?> get props => [
        profile,
        ashaWorkerName,
        doctorName,
        latestVitals,
        latestEpds,
        latestRiskScore,
        riskSeverity,
      ];
}
