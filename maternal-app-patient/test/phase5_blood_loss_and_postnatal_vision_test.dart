import 'dart:typed_data';

import 'package:chiguru_app_interface/features/blood_loss_screener/services/blood_loss_screener_service.dart';
import 'package:chiguru_app_interface/features/postnatal_vision/services/postnatal_vision_screener_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';

Uint8List _makeSolidDemoPad({
  required int stainR,
  required int stainG,
  required int stainB,
  required int radiusSq,
}) {
  final canvas = img.Image(width: 128, height: 128);
  for (int y = 0; y < 128; y++) {
    for (int x = 0; x < 128; x++) {
      if (x >= 90 && y <= 22) {
        canvas.setPixelRgb(x, y, 248, 248, 246);
        continue;
      }
      final dx = x - 64;
      final dy = y - 64;
      if (dx * dx + dy * dy <= radiusSq) {
        canvas.setPixelRgb(x, y, stainR, stainG, stainB);
      } else {
        canvas.setPixelRgb(x, y, 242, 242, 240);
      }
    }
  }
  return Uint8List.fromList(img.encodePng(canvas));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BloodLossScreenerService', () {
    test('accumulates 24h blood loss and triggers P0 alert at >= 500 mL', () async {
      SharedPreferences.setMockInitialValues({});
      final svc = BloodLossScreenerService.instance;
      await svc.reset24hHistory('mother_bl_1');

      final heavyPad = _makeSolidDemoPad(
        stainR: 150,
        stainG: 18,
        stainB: 20,
        radiusSq: 2600,
      );

      final first = await svc.screenPadBytes(
        imageBytes: heavyPad,
        patientId: 'mother_bl_1',
      );
      expect(first.referenceCalibrated, isTrue);
      expect(first.estimatedVolumeMl, greaterThan(150.0));
      expect(first.lochiaStage, LochiaStage.hemorrhagic);

      // Second and third heavy pads cross 500 mL cumulative threshold
      await svc.screenPadBytes(imageBytes: heavyPad, patientId: 'mother_bl_1');
      final third = await svc.screenPadBytes(
        imageBytes: heavyPad,
        patientId: 'mother_bl_1',
      );
      expect(third.cumulative24hMl, greaterThanOrEqualTo(500.0));
      expect(third.pphAlertTriggered, isTrue);
    });
  });

  group('PostnatalVisionScreenerService', () {
    test('detects critical neonatal icterus (>= 15 mg/dL) and surgical exudate', () async {
      final svc = PostnatalVisionScreenerService.instance;

      final yellowSkin = _makeSolidDemoPad(
        stainR: 238,
        stainG: 212,
        stainB: 50,
        radiusSq: 4000,
      );
      final jaundiceRes = await svc.screenBytes(
        imageBytes: yellowSkin,
        screeningType: PostnatalScreeningType.neonatalJaundice,
        patientId: 'baby_1',
      );
      expect(jaundiceRes.bilirubinMgDl, greaterThanOrEqualTo(15.0));
      expect(jaundiceRes.jaundiceZone, JaundiceZone.palmsSolesCritical);
      expect(jaundiceRes.urgentReferralRequired, isTrue);

      final purulentWound = _makeSolidDemoPad(
        stainR: 215,
        stainG: 196,
        stainB: 70,
        radiusSq: 4000,
      );
      final woundRes = await svc.screenBytes(
        imageBytes: purulentWound,
        screeningType: PostnatalScreeningType.csectionIncision,
        patientId: 'mother_w_1',
      );
      expect(woundRes.woundStatus, WoundStatus.purulentExudate);
      expect(woundRes.urgentReferralRequired, isTrue);
    });
  });
}
