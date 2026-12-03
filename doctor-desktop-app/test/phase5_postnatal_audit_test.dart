import 'package:chiguru_doctor_desktop/core/data/demo_clinical_seed.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Phase 5 Postnatal Blood Loss & Vision Triage contracts', () {
    test('BloodLossGravimetricLog roundtrips JSON and flags >= 500 mL PPH', () {
      final logs = DemoClinicalSeed.bloodLossLogsByPatient()['pat-deepa']!;
      expect(logs, hasLength(4));

      final latest = logs.last;
      expect(latest.cumulative24hMl, 620.0);
      expect(latest.lochiaStage, LochiaStage.hemorrhagic);
      expect(latest.referenceCalibrated, isTrue);
      expect(latest.pphAlertTriggered, isTrue);

      final roundtrip = BloodLossGravimetricLog.fromJson(latest.toJson());
      expect(roundtrip, latest);
    });

    test('PostnatalVisionScreening roundtrips JSON for jaundice and C-section wound', () {
      final screenings =
          DemoClinicalSeed.postnatalVisionScreeningsByPatient()['pat-deepa']!;
      expect(screenings, hasLength(2));

      final jaundice = screenings.first;
      expect(jaundice.screeningType, PostnatalScreeningType.neonatalJaundice);
      expect(jaundice.bilirubinMgDl, 16.8);
      expect(jaundice.jaundiceZone, JaundiceZone.palmsSolesCritical);
      expect(jaundice.urgentReferralRequired, isTrue);

      final wound = screenings.last;
      expect(wound.screeningType, PostnatalScreeningType.csectionIncision);
      expect(wound.woundStatus, WoundStatus.mildErythema);

      expect(PostnatalVisionScreening.fromJson(jaundice.toJson()), jaundice);
      expect(PostnatalVisionScreening.fromJson(wound.toJson()), wound);
    });
  });
}
