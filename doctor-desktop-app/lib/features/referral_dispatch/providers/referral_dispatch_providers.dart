import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/demo_clinical_seed.dart';
import '../../../core/providers/service_providers.dart';
import '../../anemia_queue/providers/anemia_providers.dart';
import '../../cohort/models/cohort_patient_summary.dart';
import '../../cohort/providers/cohort_providers.dart';
import '../../postnatal_audit/providers/postnatal_audit_providers.dart';
import '../../pph_console/providers/pph_providers.dart';
import '../services/chiguru_referral_router_service.dart';

final chiguruReferralRouterProvider = Provider<ChiguruReferralRouterService>((ref) {
  return const ChiguruReferralRouterService();
});

final facilityReadinessRealtimeProvider = StreamProvider<String>((ref) {
  final supabase = ref.watch(supabaseDesktopServiceProvider);
  return supabase.realtimeTableChanges.where(
    (table) =>
        table == ChiguruSchema.facilityReadinessTable ||
        table == ChiguruSchema.ambulanceDispatchesTable,
  );
});

final facilityReadinessProvider =
    FutureProvider<List<FacilityReadinessSnapshot>>((ref) async {
  ref.watch(facilityReadinessRealtimeProvider);
  final supabase = ref.watch(supabaseDesktopServiceProvider);
  final remote = await supabase.fetchFacilityReadiness();
  return remote.isNotEmpty ? remote : DemoClinicalSeed.chiguruFacilities();
});

class ReferralDispatchItem {
  final CohortPatientSummary patient;
  final MaternalAcuityRequirement acuity;
  final AmbulanceDispatchPlan plan;

  const ReferralDispatchItem({
    required this.patient,
    required this.acuity,
    required this.plan,
  });
}

class ReferralDispatchNotifier
    extends StateNotifier<AsyncValue<List<ReferralDispatchItem>>> {
  final Ref _ref;

  ReferralDispatchNotifier(this._ref) : super(const AsyncValue.loading()) {
    refresh();
  }

  Future<void> refresh() async {
    try {
      final router = _ref.read(chiguruReferralRouterProvider);
      final facilities = await _ref.read(facilityReadinessProvider.future);
      final cohort = await _ref.read(cohortRegistryProvider.future);
      final supabase = _ref.read(supabaseDesktopServiceProvider);

      final remoteDispatches = await supabase.fetchAmbulanceDispatches();
      final remoteByPatient = {
        for (final d in remoteDispatches) d.patientId: d,
      };

      final anemiaList = _ref.read(anemiaQueueProvider).valueOrNull ?? const [];
      final pphList = _ref.read(allPphAssessmentsProvider).valueOrNull ?? const [];
      final bloodLossList =
          _ref.read(allBloodLossLogsProvider).valueOrNull ?? const [];
      final visionMap = DemoClinicalSeed.postnatalVisionScreeningsByPatient();

      final items = <ReferralDispatchItem>[];
      for (final c in cohort) {
        final pId = c.profile.id;
        final anemia = anemiaList.where((a) => a.screening.patientId == pId).toList();
        final pph = pphList.where((p) => p.patientId == pId).toList();
        final bloodLoss = bloodLossList.where((b) => b.patientId == pId).toList();
        final visions = visionMap[pId] ?? const [];

        final maxBili = visions
            .where((v) => v.bilirubinMgDl != null)
            .map((v) => v.bilirubinMgDl!)
            .fold<double?>(null, (prev, el) => prev == null || el > prev ? el : prev);

        final acuity = router.inferAcuity(
          riskScore: c.latestRiskScore,
          systolicBp: c.latestVitals?.systolicBp,
          gestationalWeek: c.gestationalWeek,
          hbGdl: anemia.isNotEmpty
              ? anemia.first.screening.estimatedHbGdl
              : c.latestVitals?.hemoglobin,
          cumulativeBloodLossMl:
              bloodLoss.isNotEmpty ? bloodLoss.last.cumulative24hMl : null,
          bilirubinMgDl: maxBili,
          pphPreCrash: pph.any((p) => p.riskTier.isUrgent),
        );

        final existing = remoteByPatient[pId];
        final plan = existing ??
            router.recommendPlan(
              patientId: pId,
              originPhc: c.phcCenter,
              acuity: acuity,
              facilities: facilities,
            );

        items.add(ReferralDispatchItem(patient: c, acuity: acuity, plan: plan));
      }

      items.sort((a, b) => b.patient.latestRiskScore.compareTo(a.patient.latestRiskScore));
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> dispatchAmbulance(ReferralDispatchItem item) async {
    final supabase = _ref.read(supabaseDesktopServiceProvider);
    final firebase = _ref.read(firebaseDesktopBridgeProvider);
    final updatedPlan =
        item.plan.copyWith(status: AmbulanceDispatchStatus.dispatched);

    await supabase.dispatchAmbulancePlan(updatedPlan);

    await firebase.publishLiveAlertToRtdb(
      district: item.patient.phcCenter,
      patientId: item.patient.profile.id,
      payload: {
        'alert_id': updatedPlan.id,
        'patient_id': item.patient.profile.id,
        'device_id': 'phc-command-desk',
        'alert_type': 'AMBULANCE_DISPATCHED',
        'risk_score': item.patient.latestRiskScore,
        'notes':
            '${updatedPlan.ambulanceAssigned} dispatched to ${updatedPlan.targetFacilityName} (ETA ${updatedPlan.estimatedEtaMinutes}m).',
        'recorded_at': DateTime.now().toUtc().toIso8601String(),
      },
    );

    await firebase.sendFcmNotification(
      deviceToken: item.patient.profile.fcmToken,
      topic:
          'phc_${item.patient.phcCenter.toLowerCase().replaceAll(' ', '_')}',
      targetLabel:
          '${item.patient.profile.fullName} & ${item.patient.ashaWorkerName}',
      title: '108 / PHC Ambulance Dispatched (${updatedPlan.estimatedEtaMinutes}m ETA)',
      body:
          'Unit ${updatedPlan.ambulanceAssigned} en route to ${updatedPlan.targetFacilityName}. ${updatedPlan.routeNotes}',
    );

    final current = List<ReferralDispatchItem>.from(state.valueOrNull ?? const []);
    final idx =
        current.indexWhere((e) => e.patient.profile.id == item.patient.profile.id);
    if (idx >= 0) {
      current[idx] = ReferralDispatchItem(
        patient: item.patient,
        acuity: item.acuity,
        plan: updatedPlan,
      );
      state = AsyncValue.data(current);
    }
  }

  /// Injects an Agumbe Ghat monsoon landslide detour ambulance route for
  /// offline hackathon judge cascade demos.
  void simulateAgumbeP0Cascade(String patientId) {
    final current = List<ReferralDispatchItem>.from(state.valueOrNull ?? const []);
    final idx = current.indexWhere((e) => e.patient.profile.id == patientId);
    if (idx < 0) return;

    final existing = current[idx];
    final cascadePlan = AmbulanceDispatchPlan(
      id: existing.plan.id,
      patientId: patientId,
      alertId: 'sim-p0-agumbe-$patientId',
      createdAt: DateTime.now().toUtc(),
      originVillage: 'Agumbe Ghat / Megaravalli Corridor',
      targetFacilityName: 'McGann District Hospital & NICU, Shivamogga',
      facilityTier: FacilityTier.districtTertiaryNicu,
      estimatedEtaMinutes: 46,
      monsoonHazardLevel: MonsoonHazardLevel.landslideDetour,
      routeNotes:
          'LIVE P0 CASCADE: Agumbe Ghat landslide detour active • Tunga bridge clear for 108 ALS KA-14-G-1084.',
      ambulanceAssigned: '108 ALS • KA-14-G-1084',
      status: AmbulanceDispatchStatus.dispatched,
    );
    current[idx] = ReferralDispatchItem(
      patient: existing.patient,
      acuity: existing.acuity,
      plan: cascadePlan,
    );
    state = AsyncValue.data(current);
  }
}

final referralDispatchProvider = StateNotifierProvider<ReferralDispatchNotifier,
    AsyncValue<List<ReferralDispatchItem>>>((ref) {
  return ReferralDispatchNotifier(ref);
});

final selectedPatientDispatchItemProvider =
    Provider<ReferralDispatchItem?>((ref) {
  final patientId = ref.watch(selectedPatientIdProvider);
  final items = ref.watch(referralDispatchProvider).valueOrNull ?? const [];
  for (final item in items) {
    if (item.patient.profile.id == patientId) return item;
  }
  return null;
});
