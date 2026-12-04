import 'package:chiguru_app_interface/features/metabolic_tracker/services/metabolic_tracker_service.dart';
import 'package:chiguru_app_interface/features/referral_tracker/services/referral_tracker_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MetabolicTrackerService (Feature #10)', () {
    final service = MetabolicTrackerService.instance;

    test('classifies normal, borderline, DIPSI OGTT, and insulin review tiers', () {
      expect(
        service.classifyGdmRisk(
          fastingGlucoseMgDl: 88,
          postprandial1hMgDl: 142,
          postprandial2hMgDl: 112,
          ogtt75gFlag: false,
        ),
        GdmRiskTier.normal,
      );

      expect(
        service.classifyGdmRisk(
          fastingGlucoseMgDl: 97,
          postprandial2hMgDl: 118,
          ogtt75gFlag: false,
        ),
        GdmRiskTier.borderlineDietControl,
      );

      expect(
        service.classifyGdmRisk(
          fastingGlucoseMgDl: 90,
          postprandial2hMgDl: 145,
          ogtt75gFlag: true,
        ),
        GdmRiskTier.borderlineDietControl,
      );

      expect(
        service.classifyGdmRisk(
          fastingGlucoseMgDl: 110,
          postprandial2hMgDl: 170,
          ogtt75gFlag: true,
        ),
        GdmRiskTier.gdmInsulinReview,
      );
    });

    test('flags elevated pregnancy TSH >= 3.0 mIU/L', () {
      expect(service.isTshElevated(2.1), isFalse);
      expect(service.isTshElevated(3.4), isTrue);
    });

    test('logReading records classified log in patient history', () async {
      final log = await service.logReading(
        patientId: 'test_pat_gdm',
        fastingGlucoseMgDl: 108,
        postprandial1hMgDl: 195,
        postprandial2hMgDl: 165,
        ogtt75gFlag: true,
        tshMiuL: 3.5,
        dietaryAdherenceScore: 70,
        syncToCloud: false,
        updateDigitalTwin: false,
      );

      expect(log.gdmRiskTier, GdmRiskTier.gdmInsulinReview);
      expect(service.getHistory('test_pat_gdm').first.id, log.id);
    });
  });

  group('ReferralTrackerService (Feature #11)', () {
    final service = ReferralTrackerService.instance;

    test('computes hazard-adjusted remaining ETA and arrived zero ETA', () {
      final createdAt = DateTime.utc(2026, 7, 15, 10, 0);
      final enRoutePlan = AmbulanceDispatchPlan(
        id: 'disp_1',
        patientId: 'pat_1',
        alertId: 'alert_1',
        createdAt: createdAt,
        originVillage: 'Agumbe',
        targetFacilityName: 'McGann District Hospital',
        facilityTier: FacilityTier.districtTertiaryNicu,
        estimatedEtaMinutes: 35,
        monsoonHazardLevel: MonsoonHazardLevel.landslideDetour,
        routeNotes: 'Agumbe Ghat landslide detour active',
        ambulanceAssigned: '108 ALS • KA-14-G-1084',
        status: AmbulanceDispatchStatus.enRoute,
      );

      final eta = service.computeRemainingEtaMinutes(
        enRoutePlan,
        now: createdAt.add(const Duration(minutes: 10)),
      );
      expect(
        eta,
        35 + MonsoonHazardLevel.landslideDetour.etaPenaltyMinutes - 10,
      );

      final arrivedPlan = enRoutePlan.copyWith(
        status: AmbulanceDispatchStatus.arrived,
      );
      expect(
        service.computeRemainingEtaMinutes(arrivedPlan, now: createdAt),
        0,
      );
    });

    test('provides Chiguru offline fallback dispatch and RCH packet streams',
        () async {
      final dispatches =
          await service.watchDispatches('pat_offline_test').first;
      final packets =
          await service.watchReferralPackets('pat_offline_test').first;

      expect(dispatches, isNotEmpty);
      expect(dispatches.first.targetFacilityName, contains('McGann'));
      expect(packets, isNotEmpty);
      expect(packets.first.sbarSummary, isNotEmpty);
    });
  });
}
