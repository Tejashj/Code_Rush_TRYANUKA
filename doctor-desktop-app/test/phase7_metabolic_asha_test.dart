import 'package:chiguru_doctor_desktop/core/data/demo_clinical_seed.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Phase 7 Metabolic & ASHA Field Ops contracts', () {
    test('MetabolicGlycemicLog roundtrips JSON including DIPSI threshold breach', () {
      final logs = DemoClinicalSeed.metabolicLogsByPatient()['pat-lakshmi']!;
      expect(logs, hasLength(4));

      final latest = logs.last;
      expect(latest.fastingGlucoseMgDl, 104);
      expect(latest.postprandial2hMgDl, 168);
      expect(latest.ogtt75gFlag, isTrue);
      expect(latest.gdmRiskTier, GdmRiskTier.gdmInsulinReview);

      expect(MetabolicGlycemicLog.fromJson(latest.toJson()), latest);
    });

    test('AshaFieldVisitLog roundtrips JSON for MedMesh & Offline Queue Replay', () {
      final visits = DemoClinicalSeed.ashaFieldVisits();
      expect(visits.length, greaterThanOrEqualTo(4));
      expect(
        visits.any((v) => v.syncTransport == AshaSyncTransport.medmeshBleHop),
        isTrue,
      );
      expect(
        visits.any((v) => v.syncTransport == AshaSyncTransport.offlineQueueReplay),
        isTrue,
      );

      for (final visit in visits) {
        expect(AshaFieldVisitLog.fromJson(visit.toJson()), visit);
      }
    });
  });
}
