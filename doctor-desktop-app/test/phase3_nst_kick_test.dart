import 'package:chiguru_doctor_desktop/core/data/demo_clinical_seed.dart';
import 'package:chiguru_doctor_desktop/core/extensions/chiguru_shared_extensions.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Phase 3 NST & Kick/Contraction contracts', () {
    test('DopplerNstResult roundtrips JSON including deceleration_alert', () {
      final strips = DemoClinicalSeed.dopplerNstStripsByPatient()['pat-kavitha']!;
      expect(strips, hasLength(1));

      final strip = strips.first;
      expect(strip.nstClassification, NstClassification.decelerationAlert);
      expect(strip.decelerationsCount, 3);
      expect(strip.isSimulatedSource, isTrue);
      expect(strip.fhrTraceBpm, hasLength(40));

      final roundtrip = DopplerNstResult.fromJson(strip.toJson());
      expect(roundtrip, strip);
    });

    test('FetalKickContractionLog roundtrips JSON and computes kicks/hr', () {
      final deepaLogs =
          DemoClinicalSeed.kickContractionLogsByPatient()['pat-deepa']!;
      expect(deepaLogs, hasLength(1));
      expect(deepaLogs.first.laborStageInference, LaborStageInference.activeLabor);
      expect(deepaLogs.first.avgContractionIntervalSec, 240);

      final kavithaLogs =
          DemoClinicalSeed.kickContractionLogsByPatient()['pat-kavitha']!;
      expect(kavithaLogs.first.reducedMovementAlert, isTrue);
      expect(kavithaLogs.first.kicksPerHour, 3.0);

      final roundtrip =
          FetalKickContractionLog.fromJson(kavithaLogs.first.toJson());
      expect(roundtrip, kavithaLogs.first);
    });
  });
}
