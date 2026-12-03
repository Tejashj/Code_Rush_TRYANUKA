import 'dart:io';
import 'package:chiguru_doctor_desktop/core/data/demo_clinical_seed.dart';
import 'package:chiguru_doctor_desktop/features/district_analytics/providers/district_analytics_providers.dart';
import 'package:chiguru_doctor_desktop/features/referral_dispatch/services/referral_handover_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Phase 8 RCH Analytics & Clinical Referral Packet', () {
    test('ClinicalReferralPacket roundtrips JSON cleanly', () {
      final packet = ClinicalReferralPacket(
        packetId: 'rch-pat-kavitha-01',
        patientId: 'pat-kavitha',
        patientName: 'Kavitha Hegde',
        gestationalWeeks: 34,
        originFacility: 'Thirthahalli PHC',
        destinationFacility: 'Sagara FRU-CHC',
        urgencyTier: 'P0',
        sbarSummary: 'S: P0 preeclampsia | R: MgSO4 & FRU transfer',
        latestVitalsSummary: 'BP 164/108 mmHg | SpO2 93.8%',
        activeRiskFlags: const ['BP Drift +46 mmHg', 'Visual Scotoma'],
        transportPlanId: 'disp-pat-kavitha',
        generatedAt: DateTime.utc(2026, 12, 3, 12, 0),
        authorizedDoctorName: 'Dr. Ananya Rao (OB-GYN)',
      );

      expect(ClinicalReferralPacket.fromJson(packet.toJson()), packet);
    });

    test('buildNhmLineListCsv and saveNhmCsvReport export high-risk mothers',
        () async {
      final cohort = DemoClinicalSeed.initialCohort();
      final metrics = DistrictRchMetrics(
        totalCohort: cohort.length,
        p0Count: 2,
        p1Count: 1,
        preeclampsiaDriftCount: 3,
        severeAnemiaCount: 1,
        gdmDipsiCount: 2,
        postpartumPphCount: 1,
        avgP0AckLatencyMin: 3.5,
        ashaVisitCompletionPct: 75.0,
        medmeshSyncRecoveryPct: 75.0,
        phcBreakdown: const [],
        highRiskLineList: cohort
            .where((c) =>
                c.riskSeverity == RiskSeverity.critical ||
                c.riskSeverity == RiskSeverity.high)
            .toList(),
      );

      final csv = buildNhmLineListCsv(metrics);
      expect(csv, contains('Patient ID,Mother Name,PHC Center'));
      expect(csv, contains('Kavitha Hegde'));

      final tempDir = await Directory.systemTemp.createTemp('chiguru_csv_test_');
      addTearDown(() => tempDir.delete(recursive: true));
      final savedPath = await saveNhmCsvReport(csv, overrideDirectory: tempDir);
      expect(savedPath, isNotNull);
      expect(File(savedPath!).existsSync(), isTrue);
    });

    test('ReferralHandoverService formats Markdown and print-ready HTML slip', () {
      final packet = ClinicalReferralPacket(
        packetId: 'rch-pat-deepa-01',
        patientId: 'pat-deepa',
        patientName: 'Deepa Kulal',
        gestationalWeeks: 37,
        originFacility: 'Sringeri PHC',
        destinationFacility: 'McGann District Tertiary Hospital & NICU',
        urgencyTier: 'P0',
        sbarSummary: 'S: Occult PPH + Bilirubin 16.8',
        latestVitalsSummary: 'BP 114/76 | HR 128',
        activeRiskFlags: const ['PPH Reserve 28/100', 'Bilirubin 16.8 mg/dL'],
        transportPlanId: 'disp-pat-deepa',
        generatedAt: DateTime.utc(2026, 12, 3, 12, 5),
        authorizedDoctorName: 'Dr. Divya Shenoy (PHC)',
      );
      final plan = AmbulanceDispatchPlan(
        id: 'disp-pat-deepa',
        patientId: 'pat-deepa',
        createdAt: DateTime.utc(2026, 12, 3, 12, 5),
        originVillage: 'Sringeri PHC',
        targetFacilityName: 'McGann District Tertiary Hospital & NICU',
        facilityTier: FacilityTier.districtTertiaryNicu,
        estimatedEtaMinutes: 112,
        monsoonHazardLevel: MonsoonHazardLevel.bridgeSubmerged,
        routeNotes: 'Tunga bridge detour',
        ambulanceAssigned: '108-4WD-Monsoon-ALS-02',
        status: AmbulanceDispatchStatus.dispatched,
      );

      final md = ReferralHandoverService.buildMarkdownSlip(packet, plan);
      final html = ReferralHandoverService.buildPrintableHtmlSlip(packet, plan);

      expect(md, contains('OFFICIAL RCH / NHM MATERNAL REFERRAL HANDOVER SLIP'));
      expect(md, contains('Deepa Kulal'));
      expect(html, contains('<!DOCTYPE html>'));
      expect(html, contains('McGann District Tertiary Hospital &amp; NICU'));
    });
  });
}
