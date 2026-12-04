import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';

/// Feature #11: Chiguru Monsoon Referral, 108 Ambulance Live Tracker & RCH Slip.
class ReferralTrackerService {
  static final ReferralTrackerService instance = ReferralTrackerService._();
  ReferralTrackerService._();

  /// Computes remaining ETA minutes accounting for monsoon corridor hazard
  /// penalty when the ambulance is not yet arrived.
  int computeRemainingEtaMinutes(
    AmbulanceDispatchPlan plan, {
    DateTime? now,
  }) {
    if (plan.status == AmbulanceDispatchStatus.arrived) return 0;
    final refNow = (now ?? DateTime.now().toUtc()).toUtc();
    final elapsedMinutes = refNow.difference(plan.createdAt.toUtc()).inMinutes;
    final totalMinutes =
        plan.estimatedEtaMinutes + plan.monsoonHazardLevel.etaPenaltyMinutes;
    final remaining = totalMinutes - (elapsedMinutes > 0 ? elapsedMinutes : 0);
    return remaining < 1 ? 1 : remaining;
  }

  /// Watches live Supabase `ambulance_dispatches` with offline Chiguru fallback.
  Stream<List<AmbulanceDispatchPlan>> watchDispatches(String patientId) async* {
    final initial =
        await SupabaseClinicalSyncService.instance.fetchAmbulanceDispatches(patientId);
    if (initial.isNotEmpty) {
      yield initial;
    } else {
      yield [_seedDispatch(patientId)];
    }

    await for (final live in SupabaseClinicalSyncService.instance
        .watchAmbulanceDispatches(patientId)) {
      if (live.isNotEmpty) {
        yield live;
      }
    }
  }

  /// Watches live Supabase `clinical_referral_packets` with offline Chiguru fallback.
  Stream<List<ClinicalReferralPacket>> watchReferralPackets(
    String patientId,
  ) async* {
    final initial = await SupabaseClinicalSyncService.instance
        .fetchClinicalReferralPackets(patientId);
    if (initial.isNotEmpty) {
      yield initial;
    } else {
      yield [_seedReferralPacket(patientId)];
    }

    await for (final live in SupabaseClinicalSyncService.instance
        .watchClinicalReferralPackets(patientId)) {
      if (live.isNotEmpty) {
        yield live;
      }
    }
  }

  Stream<Map<String, dynamic>?> watchLiveDoctorOrders(String patientId) {
    final district = LocalAuthService.activePatientDistrict;
    return FirebaseSyncService.instance.watchDoctorInstruction(
      district: district,
      patientId: patientId,
    );
  }

  AmbulanceDispatchPlan _seedDispatch(String patientId) {
    return AmbulanceDispatchPlan(
      id: 'disp_chiguru_${patientId}_1',
      patientId: patientId,
      alertId: 'alert_p1_$patientId',
      createdAt: DateTime.now().toUtc().subtract(const Duration(minutes: 6)),
      originVillage: 'Megaravalli (Thirthahalli Taluk)',
      targetFacilityName: 'McGann District Hospital & NICU, Shivamogga',
      facilityTier: FacilityTier.districtTertiaryNicu,
      estimatedEtaMinutes: 38,
      monsoonHazardLevel: MonsoonHazardLevel.heavyRainSlip,
      routeNotes:
          'Agumbe Ghat heavy rain advisory • Tunga River low-level bridge clear for 108 ALS',
      ambulanceAssigned: '108 ALS • KA-14-G-1084',
      status: AmbulanceDispatchStatus.enRoute,
    );
  }

  ClinicalReferralPacket _seedReferralPacket(String patientId) {
    final patientName = LocalAuthService.activePatientName;
    const weeks = 34;
    return ClinicalReferralPacket(
      packetId: 'RCH-SHV-${patientId.hashCode.abs() % 9000 + 1000}',
      patientId: patientId,
      patientName: patientName,
      gestationalWeeks: weeks,
      originFacility: 'Thirthahalli PHC',
      destinationFacility: 'McGann District Hospital & NICU, Shivamogga',
      urgencyTier: 'P1 Urgent Obstetric Transfer',
      sbarSummary:
          'S: ${weeks}w G2P1 with BP drift & borderline GDM.\n'
          'B: Personal baseline 112/72 mmHg; Agumbe monsoon corridor active.\n'
          'A: Digital Twin 72h Preeclampsia escalation risk.\n'
          'R: Continuous fetal monitoring, MgSO4 standby, NICU bed reserved.',
      latestVitalsSummary: 'BP 142/92 mmHg • HR 96 bpm • SpO2 97% • Temp 36.8°C',
      activeRiskFlags: const [
        'BP Drift +30 mmHg',
        'Monsoon Ghat Route',
        'RCH Priority Transfer',
      ],
      transportPlanId: 'disp_chiguru_${patientId}_1',
      generatedAt: DateTime.now().toUtc().subtract(const Duration(minutes: 8)),
      authorizedDoctorName: 'Dr. Ananya Rao (OBG, Thirthahalli PHC)',
    );
  }
}
