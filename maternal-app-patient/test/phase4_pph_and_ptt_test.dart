import 'package:chiguru_app_interface/features/cuffless_ptt/services/pulse_transit_time_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PulseTransitTimeEngine', () {
    test('extracts millisecond PTT and reflects shorter PTT as higher SBP', () {
      final engine = PulseTransitTimeEngine.instance;
      engine.calibrateFromCuff(
        cuffSystolicBp: 118.0,
        cuffDiastolicBp: 76.0,
        measuredPttMs: 220.0,
      );

      final (normEcg, normPpg) =
          PulseTransitTimeEngine.generateSimulatedEcgPpgPair(
        targetPttMs: 220.0,
      );
      final normReading = engine.computeReading(
        ecgSamples: normEcg,
        ppgSamples: normPpg,
        patientId: 'mother_ptt_1',
      );

      final (stiffEcg, stiffPpg) =
          PulseTransitTimeEngine.generateSimulatedEcgPpgPair(
        targetPttMs: 145.0,
      );
      final stiffReading = engine.computeReading(
        ecgSamples: stiffEcg,
        ppgSamples: stiffPpg,
        patientId: 'mother_ptt_1',
      );

      expect(normReading.pttMilliseconds, closeTo(220.0, 10.0));
      expect(normReading.estimatedSystolicBp, closeTo(118.0, 3.0));
      expect(stiffReading.pttMilliseconds, closeTo(145.0, 10.0));
      expect(
        stiffReading.estimatedSystolicBp,
        greaterThan(normReading.estimatedSystolicBp + 10.0),
      );
    });
  });
}
