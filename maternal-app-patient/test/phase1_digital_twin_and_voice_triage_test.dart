import 'package:chiguru_app_interface/features/digital_twin/services/personal_baseline_engine.dart';
import 'package:chiguru_app_interface/features/voice_triage/services/vernacular_clinical_mapper.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PersonalBaselineEngine', () {
    test('detects +18 mmHg personal BP drift even below static 140/90', () {
      final now = DateTime.now().toUtc();
      final readings = List.generate(
        5,
        (i) => VitalsReading(
          id: 'v_$i',
          patientId: 'mother_1',
          gestationalWeek: 30,
          systolicBp: 108.0 + (i % 2),
          diastolicBp: 70.0,
          heartRate: 78.0,
          spO2: 98.0,
          temperature: 36.7,
          respiratoryRate: 16.0,
          bloodGlucose: 92.0,
          hemoglobin: 11.8,
          bodyWeight: 58.0 + i * 0.2,
          fetalHeartRate: 142.0,
          urineProtein: 0.0,
          riskScore: 12.0,
          isAnomaly: false,
          severity: RiskSeverity.low,
          recordedAt: now.subtract(Duration(days: 5 - i)),
        ),
      );

      final baseline = PersonalBaselineEngine.instance.computeBaselineFromReadings(
        readings,
        currentSystolic: 127.0, // Still < 140, but +18.6 above personal mean!
        currentDiastolic: 82.0,
        currentWeightKg: 59.5,
      );

      expect(baseline.sampleCount, 5);
      expect(baseline.meanSystolic, closeTo(108.4, 0.5));
      expect(baseline.bpDriftDelta, greaterThan(15.0));
      expect(baseline.hasPersonalDriftAlert, isTrue);
      expect(baseline.weightDelta7dKg, closeTo(1.5, 0.1));
    });

    test('stays within baseline when drift is small', () {
      final now = DateTime.now().toUtc();
      final readings = List.generate(
        4,
        (i) => VitalsReading(
          id: 'v_$i',
          patientId: 'mother_2',
          gestationalWeek: 28,
          systolicBp: 114.0,
          diastolicBp: 74.0,
          heartRate: 76.0,
          spO2: 98.5,
          temperature: 36.6,
          respiratoryRate: 16.0,
          bloodGlucose: 90.0,
          hemoglobin: 12.0,
          bodyWeight: 62.0,
          fetalHeartRate: 140.0,
          urineProtein: 0.0,
          riskScore: 10.0,
          isAnomaly: false,
          severity: RiskSeverity.low,
          recordedAt: now.subtract(Duration(days: 4 - i)),
        ),
      );

      final baseline = PersonalBaselineEngine.instance.computeBaselineFromReadings(
        readings,
        currentSystolic: 117.0,
        currentDiastolic: 76.0,
      );

      expect(baseline.bpDriftDelta, closeTo(3.0, 0.1));
      expect(baseline.hasPersonalDriftAlert, isFalse);
    });
  });

  group('VernacularClinicalMapper', () {
    test('maps Kannada preeclampsia cluster and triggers P0 SOS', () {
      final res = VernacularClinicalMapper.parse(
        transcript: 'ತಲೆನೋವು ಮತ್ತು ಮಸುಕು ದೃಷ್ಟಿ ಇದೆ',
        patientId: 'mother_kn',
      );

      expect(res.detectedLanguage, 'kn');
      expect(res.extractedSymptoms['headache'], 'forehead');
      expect(res.extractedSymptoms['blurred_vision'], isTrue);
      expect(res.urgencyLevel, RiskSeverity.critical);
      expect(res.triggeredSos, isTrue);
      expect(res.autoFilledCheckin, isNotNull);
      expect(res.autoFilledCheckin!.blurSeverity, greaterThan(0.5));
    });

    test('maps Hindi hemorrhage phrase to P0 SOS', () {
      final res = VernacularClinicalMapper.parse(
        transcript: 'रक्तस्राव हो रहा है और सिर दर्द है',
        patientId: 'mother_hi',
      );

      expect(res.detectedLanguage, 'hi');
      expect(res.extractedSymptoms['bleeding'], isTrue);
      expect(res.extractedSymptoms['headache'], 'forehead');
      expect(res.urgencyLevel, RiskSeverity.critical);
      expect(res.triggeredSos, isTrue);
    });

    test('maps Kannada edema and reduced fetal movement accurately', () {
      final res = VernacularClinicalMapper.parse(
        transcript: 'ಕಾಲು ಊತ ಮತ್ತು ಮಗುವಿನ ಚಲನೆ ಕಡಿಮೆ',
        patientId: 'mother_kn_2',
      );

      expect(res.detectedLanguage, 'kn');
      expect(res.extractedSymptoms['pitting_edema'], 'moderate4mm');
      expect(res.extractedSymptoms['reduced_fetal_movement'], isTrue);
      expect(res.urgencyLevel, RiskSeverity.high);
      expect(res.autoFilledCheckin!.pittingEdemaDepth, 'moderate4mm');
    });
  });
}
