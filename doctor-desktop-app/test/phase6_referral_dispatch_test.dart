import 'package:chiguru_doctor_desktop/core/data/demo_clinical_seed.dart';
import 'package:chiguru_doctor_desktop/features/referral_dispatch/services/chiguru_referral_router_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Phase 6 Chiguru Referral & Facility Readiness', () {
    test('routes hemorrhageBloodBank to facility with active Blood Bank & O-Neg', () {
      const router = ChiguruReferralRouterService();
      final facilities = DemoClinicalSeed.chiguruFacilities();

      final acuity = router.inferAcuity(
        riskScore: 85.0,
        cumulativeBloodLossMl: 620.0,
        pphPreCrash: true,
      );
      expect(acuity, MaternalAcuityRequirement.hemorrhageBloodBank);

      final plan = router.recommendPlan(
        patientId: 'pat-deepa',
        originPhc: 'Sringeri PHC',
        acuity: acuity,
        facilities: facilities,
      );

      expect(plan.targetFacilityName, 'Sagara FRU-CHC');
      expect(plan.facilityTier, FacilityTier.chcFirstReferral);
      expect(plan.monsoonHazardLevel, MonsoonHazardLevel.bridgeSubmerged);
      // 42m base + 45m bridgeSubmerged + 10m CHC tier = 97m
      expect(plan.estimatedEtaMinutes, 97);

      expect(AmbulanceDispatchPlan.fromJson(plan.toJson()), plan);
    });

    test('routes neonatalNicu to District Tertiary & NICU with warmers', () {
      const router = ChiguruReferralRouterService();
      final facilities = DemoClinicalSeed.chiguruFacilities();

      final acuity = router.inferAcuity(
        riskScore: 70.0,
        bilirubinMgDl: 16.8,
      );
      expect(acuity, MaternalAcuityRequirement.neonatalNicu);

      final plan = router.recommendPlan(
        patientId: 'pat-deepa',
        originPhc: 'Thirthahalli PHC',
        acuity: acuity,
        facilities: facilities,
      );

      expect(plan.targetFacilityName, 'McGann District Tertiary Hospital & NICU');
      expect(plan.facilityTier, FacilityTier.districtTertiaryNicu);
      expect(plan.monsoonHazardLevel, MonsoonHazardLevel.heavyRainSlip);
    });
  });
}
