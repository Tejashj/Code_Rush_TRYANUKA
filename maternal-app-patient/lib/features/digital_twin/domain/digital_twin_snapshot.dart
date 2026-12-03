import 'package:chiguru_shared/chiguru_shared.dart';

/// Rolling 7-day personal physiological baseline computed from a mother's
/// historical vitals rather than static population cutoffs.
class RollingVitalsBaseline {
  final double meanSystolic;
  final double stdSystolic;
  final double meanDiastolic;
  final double stdDiastolic;
  final double meanSpo2;
  final double? meanWeightKg;
  final double weightDelta7dKg;
  final double bpDriftDelta;
  final double diastolicDriftDelta;
  final int sampleCount;
  final bool hasPersonalDriftAlert;

  const RollingVitalsBaseline({
    required this.meanSystolic,
    required this.stdSystolic,
    required this.meanDiastolic,
    required this.stdDiastolic,
    required this.meanSpo2,
    this.meanWeightKg,
    required this.weightDelta7dKg,
    required this.bpDriftDelta,
    required this.diastolicDriftDelta,
    required this.sampleCount,
    required this.hasPersonalDriftAlert,
  });
}

/// Multimodal input bundle for the 72-hour Digital Twin forecaster.
/// Supports missing-modality inference via explicit availability flags.
class DigitalTwinInput {
  final String patientId;
  final double? systolicBp;
  final double? diastolicBp;
  final double? spo2;
  final double? temperatureC;
  final double? weightKg;
  final double? hrAnomalyScore; // Ingested from external hr_anomaly_agent / bpm
  final double? subjectiveScore; // 0..1 composite from headache/visual/edema
  final double? epdsScore; // 0..30

  const DigitalTwinInput({
    required this.patientId,
    this.systolicBp,
    this.diastolicBp,
    this.spo2,
    this.temperatureC,
    this.weightKg,
    this.hrAnomalyScore,
    this.subjectiveScore,
    this.epdsScore,
  });

  bool get hasBp => systolicBp != null && diastolicBp != null;
  bool get hasSpo2 => spo2 != null;
  bool get hasTemp => temperatureC != null;
  bool get hasWeight => weightKg != null;
  bool get hasHrAnomaly => hrAnomalyScore != null;
  bool get hasSubjective => subjectiveScore != null;
  bool get hasEpds => epdsScore != null;

  /// Core 6-modality count shown in the clinical completeness indicator:
  /// BP, SpO2, Temperature, HR Anomaly, Subjective Check-in, EPDS/Weight.
  int get activeModalityCount {
    int count = 0;
    if (hasBp) count++;
    if (hasSpo2) count++;
    if (hasTemp) count++;
    if (hasHrAnomaly) count++;
    if (hasSubjective) count++;
    if (hasEpds || hasWeight) count++;
    return count;
  }
}

/// Combined output returned to UI widgets.
class DigitalTwinAssessment {
  final DigitalTwinForecast forecast;
  final RollingVitalsBaseline baseline;
  final DigitalTwinInput input;
  final bool usedNativeTflite;

  const DigitalTwinAssessment({
    required this.forecast,
    required this.baseline,
    required this.input,
    required this.usedNativeTflite,
  });
}
