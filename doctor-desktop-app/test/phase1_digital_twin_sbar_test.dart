import 'package:chiguru_doctor_desktop/core/data/demo_clinical_seed.dart';
import 'package:chiguru_doctor_desktop/features/digital_twin_inspector/models/hr_anomaly_alert.dart';
import 'package:chiguru_doctor_desktop/features/inspector/providers/inspector_providers.dart';
import 'package:chiguru_doctor_desktop/features/sbar_triage/services/sbar_triage_brief_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Phase 1 Digital Twin & SBAR', () {
    test('HrAnomalyAlert parses Teammate 1 hr_anomaly_alerts schema', () {
      final alert = HrAnomalyAlert.fromJson({
        'id': 'hra-101',
        'patient_id': 'pat-lakshmi',
        'heart_rate_bpm': 124,
        'baseline_hr_bpm': 80,
        'z_score': 3.4,
        'anomaly_type': 'HR_SPIKE_HYPOXIA_COUPLED',
        'severity': 'critical',
        'recorded_at': '2026-12-03T11:00:00Z',
      });

      expect(alert.patientId, 'pat-lakshmi');
      expect(alert.deltaBpm, 44);
      expect(alert.severity, RiskSeverity.critical);
      expect(alert.summary, contains('124 bpm'));
    });

    test('SbarTriageBriefService generates guardrailed offline SBAR brief', () async {
      final cohort = DemoClinicalSeed.initialCohort();
      final kavitha = cohort.firstWhere((c) => c.profile.id == 'pat-kavitha');
      final vitals = DemoClinicalSeed.vitalsHistoryByPatient()['pat-kavitha']!;
      final epds = DemoClinicalSeed.epdsByPatient()['pat-kavitha']!;
      final subj = DemoClinicalSeed.subjectiveByPatient()['pat-kavitha']!;
      final rx = DemoClinicalSeed.prescriptionsByPatient()['pat-kavitha']!;
      final forecast = DemoClinicalSeed.digitalTwinForecastsByPatient()['pat-kavitha'];
      final hr = DemoClinicalSeed.hrAnomalyAlertsByPatient()['pat-kavitha']!;
      final voice = DemoClinicalSeed.voiceTriageLogsByPatient()['pat-kavitha']!;

      final bundle = PatientClinicalBundle(
        summary: kavitha,
        vitalsHistory: vitals,
        epdsHistory: epds,
        subjectiveCheckins: subj,
        prescriptions: rx,
        appointments: const [],
      );

      final service = SbarTriageBriefService();
      final brief = await service.generateBrief(
        bundle: bundle,
        forecast: forecast,
        hrAnomalies: hr,
        voiceLogs: voice,
        allowRemoteLlm: false,
      );

      expect(brief.sourceLabel, 'Offline Clinical Rules');
      expect(brief.situation, contains('Kavitha Hegde'));
      expect(brief.background, contains('118/76'));
      expect(brief.assessment, contains('72h Twin Risk'));
      expect(brief.recommendation, contains('24h urine protein'));
      expect(brief.disclaimer, contains('not an autonomous diagnosis'));
    });
  });
}
