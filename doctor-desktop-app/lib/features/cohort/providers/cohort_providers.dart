import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/demo_clinical_seed.dart';
import '../../../core/providers/service_providers.dart';
import '../models/cohort_patient_summary.dart';

final cohortSearchQueryProvider = StateProvider<String>((ref) => '');
final cohortPhcFilterProvider = StateProvider<String>((ref) => 'All PHCs');
final cohortSeverityFilterProvider = StateProvider<RiskSeverity?>((ref) => null);

final cohortRegistryProvider = FutureProvider<List<CohortPatientSummary>>((ref) async {
  final supabase = ref.watch(supabaseDesktopServiceProvider);

  final patients = await supabase.fetchProfiles(role: ChiguruUserRole.patient);
  if (patients.isEmpty) {
    return DemoClinicalSeed.initialCohort();
  }

  final ashas = await supabase.fetchProfiles(role: ChiguruUserRole.ashaWorker);
  final doctors = await supabase.fetchProfiles(role: ChiguruUserRole.doctor);
  final assignments = await supabase.fetchAshaAssignments();
  final vitals = await supabase.fetchVitalsLogs(limit: 300);

  final ashaNames = {for (final a in ashas) a.id: a.fullName};
  final docNames = {for (final d in doctors) d.id: d.fullName};
  final assignmentByPatient = {for (final a in assignments) a.patientId: a.ashaWorkerId};

  final latestVitalsByPatient = <String, VitalsReading>{};
  for (final v in vitals) {
    final existing = latestVitalsByPatient[v.patientId];
    if (existing == null || v.recordedAt.isAfter(existing.recordedAt)) {
      latestVitalsByPatient[v.patientId] = v;
    }
  }

  final list = patients.map((p) {
    final ashaId = p.ashaWorkerId ?? assignmentByPatient[p.id];
    final latestV = latestVitalsByPatient[p.id];
    final score = latestV?.riskScore ?? 15.0;
    return CohortPatientSummary(
      profile: p,
      ashaWorkerName: ashaNames[ashaId] ?? 'Unassigned ASHA',
      doctorName: docNames[p.consultingDoctorId] ?? 'Unassigned MO',
      latestVitals: latestV,
      latestRiskScore: score,
      riskSeverity: latestV?.severity ?? RiskSeverity.fromScore(score),
    );
  }).toList();

  list.sort((a, b) => b.latestRiskScore.compareTo(a.latestRiskScore));
  return list;
});

final availablePhcsProvider = Provider<List<String>>((ref) {
  final cohort = ref.watch(cohortRegistryProvider).valueOrNull ?? const [];
  final set = <String>{'All PHCs', ...cohort.map((c) => c.phcCenter)};
  return set.toList();
});

final filteredCohortProvider = Provider<AsyncValue<List<CohortPatientSummary>>>((ref) {
  final cohortAsync = ref.watch(cohortRegistryProvider);
  final query = ref.watch(cohortSearchQueryProvider).trim().toLowerCase();
  final phcFilter = ref.watch(cohortPhcFilterProvider);
  final sevFilter = ref.watch(cohortSeverityFilterProvider);

  return cohortAsync.whenData((list) {
    return list.where((row) {
      if (phcFilter != 'All PHCs' && row.phcCenter != phcFilter) {
        return false;
      }
      if (sevFilter != null && row.riskSeverity != sevFilter) {
        return false;
      }
      if (query.isNotEmpty) {
        final haystack = [
          row.profile.fullName,
          row.profile.phoneNumber ?? '',
          row.ashaWorkerName,
          row.doctorName,
          row.phcCenter,
        ].join(' ').toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList();
  });
});
