import 'package:chiguru_doctor_desktop/core/data/demo_clinical_seed.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Phase 2 Anemia & Camera-PPG contracts', () {
    test('DemoClinicalSeed includes severe Hb < 7.0 g/dL referral case', () {
      final screenings = DemoClinicalSeed.anemiaScreenings();
      final severe = screenings.where((s) => s.anemiaTier == AnemiaTier.severe).toList();

      expect(severe, isNotEmpty);
      expect(severe.first.estimatedHbGdl, 6.4);
      expect(severe.first.needsIronSucroseReferral, isTrue);
      expect(severe.first.whiteBalanceCalibrated, isTrue);
      expect(severe.first.captureSite, AnemiaCaptureSite.conjunctiva);
    });

    test('DemoClinicalSeed generates 600-sample 20s Camera-PPG waveform', () {
      final ppgMap = DemoClinicalSeed.cameraPpgReadingsByPatient();
      final kavithaReadings = ppgMap['pat-kavitha']!;

      expect(kavithaReadings, hasLength(1));
      final reading = kavithaReadings.first;
      expect(reading.waveformSamples, hasLength(600));
      expect(reading.signalQualityIndex, greaterThan(0.8));
      expect(reading.hrvRmssdMs, greaterThan(0));
    });
  });
}
