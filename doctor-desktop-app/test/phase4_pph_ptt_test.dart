import 'package:chiguru_doctor_desktop/core/data/demo_clinical_seed.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Phase 4 PPH & PTT contracts', () {
    test('DemoClinicalSeed includes occult PPH pre_crash_warning case', () {
      final assessments = DemoClinicalSeed.pphShockAssessmentsByPatient()['pat-deepa']!;
      expect(assessments, hasLength(1));

      final occult = assessments.first;
      expect(occult.systolicBp, 114.0);
      expect(occult.shockIndex, 1.12);
      expect(occult.compensatoryReserveScore, 28.0);
      expect(occult.riskTier, PphRiskTier.preCrashWarning);
      expect(occult.dicroticNotchPresent, isFalse);
      expect(occult.estimatedMinutesToDecompensation, 30);

      final roundtrip = PphShockAssessment.fromJson(occult.toJson());
      expect(roundtrip, occult);
    });

    test('CufflessPttReading roundtrips JSON and tracks inverse PTT/BP', () {
      final logs = DemoClinicalSeed.cufflessPttLogsByPatient()['pat-kavitha']!;
      expect(logs.length, greaterThanOrEqualTo(8));
      expect(logs.first.calibrationSource, 'oscillometric_cuff');
      expect(logs.last.pttMilliseconds, lessThan(logs.first.pttMilliseconds));
      expect(logs.last.estimatedSystolicBp, greaterThan(logs.first.estimatedSystolicBp));

      final roundtrip = CufflessPttReading.fromJson(logs.last.toJson());
      expect(roundtrip, logs.last);
    });
  });
}
