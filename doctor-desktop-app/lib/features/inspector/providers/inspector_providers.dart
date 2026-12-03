import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/demo_clinical_seed.dart';
import '../../../core/providers/service_providers.dart';
import '../../cohort/models/cohort_patient_summary.dart';
import '../../cohort/providers/cohort_providers.dart';

class PatientClinicalBundle {
  final CohortPatientSummary summary;
  final List<VitalsReading> vitalsHistory;
  final List<EpdsRecord> epdsHistory;
  final List<SubjectiveCheckin> subjectiveCheckins;
  final List<PrescriptionAlert> prescriptions;
  final List<Map<String, dynamic>> appointments;

  const PatientClinicalBundle({
    required this.summary,
    required this.vitalsHistory,
    required this.epdsHistory,
    required this.subjectiveCheckins,
    required this.prescriptions,
    required this.appointments,
  });
}

final selectedPatientClinicalBundleProvider =
    FutureProvider<PatientClinicalBundle?>((ref) async {
  final patientId = ref.watch(selectedPatientIdProvider);
  final cohort = await ref.watch(cohortRegistryProvider.future);
  if (cohort.isEmpty) return null;

  final summary = cohort.firstWhere(
    (c) => c.profile.id == patientId,
    orElse: () => cohort.first,
  );

  final supabase = ref.watch(supabaseDesktopServiceProvider);
  final demoVitals = DemoClinicalSeed.vitalsHistoryByPatient();
  final demoEpds = DemoClinicalSeed.epdsByPatient();
  final demoSubj = DemoClinicalSeed.subjectiveByPatient();
  final demoRx = DemoClinicalSeed.prescriptionsByPatient();

  final remoteVitals = await supabase.fetchVitalsLogs(patientId: summary.profile.id);
  final remoteEpds = await supabase.fetchEpdsAssessments(patientId: summary.profile.id);
  final remoteSubj = await supabase.fetchSubjectiveCheckins(patientId: summary.profile.id);
  final remoteRx = await supabase.fetchPrescriptionAlerts(patientId: summary.profile.id);
  final remoteAppointments = await supabase.fetchAppointments(patientId: summary.profile.id);

  final vitals = remoteVitals.isNotEmpty
      ? (List<VitalsReading>.from(remoteVitals)
        ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt)))
      : (demoVitals[summary.profile.id] ?? const []);

  final epds = remoteEpds.isNotEmpty
      ? (List<EpdsRecord>.from(remoteEpds)
        ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt)))
      : (demoEpds[summary.profile.id] ?? const []);

  final subj = remoteSubj.isNotEmpty
      ? remoteSubj
      : (demoSubj[summary.profile.id] ?? const []);

  final rx = remoteRx.isNotEmpty
      ? remoteRx
      : (demoRx[summary.profile.id] ?? const []);

  return PatientClinicalBundle(
    summary: summary,
    vitalsHistory: vitals,
    epdsHistory: epds,
    subjectiveCheckins: subj,
    prescriptions: rx,
    appointments: remoteAppointments,
  );
});
