import 'package:chiguru_shared/chiguru_shared.dart';
import '../../../core/data/demo_clinical_seed.dart';

enum MaternalAcuityRequirement {
  standardPhc,
  preeclampsiaMgso4,
  hemorrhageBloodBank,
  neonatalNicu,
}

/// Terrain- and monsoon-hazard-aware referral routing engine for Chiguru PHCs.
class ChiguruReferralRouterService {
  const ChiguruReferralRouterService();

  MaternalAcuityRequirement inferAcuity({
    required double riskScore,
    double? systolicBp,
    int? gestationalWeek,
    double? hbGdl,
    double? cumulativeBloodLossMl,
    double? bilirubinMgDl,
    bool pphPreCrash = false,
  }) {
    if ((gestationalWeek != null && gestationalWeek < 34 && riskScore >= 60) ||
        (bilirubinMgDl != null && bilirubinMgDl >= 15.0)) {
      return MaternalAcuityRequirement.neonatalNicu;
    }
    if (pphPreCrash ||
        (cumulativeBloodLossMl != null && cumulativeBloodLossMl >= 500.0) ||
        (hbGdl != null && hbGdl < 7.0)) {
      return MaternalAcuityRequirement.hemorrhageBloodBank;
    }
    if ((systolicBp != null && systolicBp >= 140) || riskScore >= 70) {
      return MaternalAcuityRequirement.preeclampsiaMgso4;
    }
    return MaternalAcuityRequirement.standardPhc;
  }

  AmbulanceDispatchPlan recommendPlan({
    required String patientId,
    String? alertId,
    required String originPhc,
    required MaternalAcuityRequirement acuity,
    required List<FacilityReadinessSnapshot> facilities,
  }) {
    final hazards = DemoClinicalSeed.chiguruRouteHazards();
    final routeMeta = hazards[originPhc] ??
        (
          hazard: MonsoonHazardLevel.clear,
          baseEtaMin: 25,
          routeNote: 'Standard Chiguru PHC corridor open.',
        );

    final target = _selectBestFacility(acuity: acuity, facilities: facilities);
    final tierExtraMin = target.facilityTier == FacilityTier.districtTertiaryNicu
        ? 25
        : (target.facilityTier == FacilityTier.chcFirstReferral ? 10 : 0);
    final adjustedEta =
        routeMeta.baseEtaMin + routeMeta.hazard.etaPenaltyMinutes + tierExtraMin;

    final unit = routeMeta.hazard == MonsoonHazardLevel.clear
        ? '108-Chiguru-ALS-04'
        : '108-4WD-Monsoon-ALS-02';

    final acuityReason = switch (acuity) {
      MaternalAcuityRequirement.hemorrhageBloodBank =>
        'Requires active Blood Bank (O-Neg) & Delivery Bed',
      MaternalAcuityRequirement.neonatalNicu =>
        'Requires Tertiary NICU Warmers (${target.availableNicuWarmers} free)',
      MaternalAcuityRequirement.preeclampsiaMgso4 =>
        'Requires MgSO4 (${target.mgso4VialsReady} vials) & FRU Stabilization',
      MaternalAcuityRequirement.standardPhc =>
        'Standard PHC Obstetric Evaluation',
    };

    return AmbulanceDispatchPlan(
      id: 'disp-$patientId',
      patientId: patientId,
      alertId: alertId,
      createdAt: DateTime.now().toUtc(),
      originVillage: originPhc,
      targetFacilityName: target.facilityName,
      facilityTier: target.facilityTier,
      estimatedEtaMinutes: adjustedEta,
      monsoonHazardLevel: routeMeta.hazard,
      routeNotes: '$acuityReason • ${routeMeta.routeNote}',
      ambulanceAssigned: unit,
      status: AmbulanceDispatchStatus.recommended,
    );
  }

  FacilityReadinessSnapshot _selectBestFacility({
    required MaternalAcuityRequirement acuity,
    required List<FacilityReadinessSnapshot> facilities,
  }) {
    final candidates = List<FacilityReadinessSnapshot>.from(facilities);

    bool matches(FacilityReadinessSnapshot f) {
      if (f.availableDeliveryBeds <= 0) return false;
      return switch (acuity) {
        MaternalAcuityRequirement.hemorrhageBloodBank =>
          f.bloodBankActive && f.oNegativeUnits > 0,
        MaternalAcuityRequirement.neonatalNicu =>
          f.facilityTier == FacilityTier.districtTertiaryNicu &&
              f.availableNicuWarmers > 0,
        MaternalAcuityRequirement.preeclampsiaMgso4 =>
          f.facilityTier != FacilityTier.phc && f.mgso4VialsReady >= 4,
        MaternalAcuityRequirement.standardPhc => true,
      };
    }

    final valid = candidates.where(matches).toList();
    if (valid.isNotEmpty) {
      valid.sort((a, b) => a.facilityTier.index.compareTo(b.facilityTier.index));
      return valid.first;
    }

    // Fallback to highest-tier facility if lower tiers lack required capability.
    candidates.sort((a, b) => b.facilityTier.index.compareTo(a.facilityTier.index));
    return candidates.first;
  }
}
