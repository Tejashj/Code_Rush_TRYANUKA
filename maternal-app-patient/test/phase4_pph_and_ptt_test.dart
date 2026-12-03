import 'package:chiguru_app_interface/features/cuffless_ptt/services/pulse_transit_time_engine.dart';
import 'package:chiguru_app_interface/features/pph_shock/services/pph_shock_analyzer_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PphShockAnalyzerService', () {
    test('detects stable reserve vs pre_crash_warning even before SBP drops below 100', () async {
      final svc = PphShockAnalyzerService.instance;

      final (stableEcg, stablePpg, stableSbp) =
          PphShockAnalyzerService.generateSimulatedDualWaveforms(stage: 0);
      final stableRes = await svc.assessDualWaveforms(
        ecgSamples: stableEcg,
        ppgSamples: stablePpg,
        systolicBp: stableSbp,
        patientId: 'mother_pph_0',
        autoEscalateUrgent: false,
      );

      expect(stableRes.riskTier, PphRiskTier.stable);
      expect(stableRes.compensatoryReserveScore, greaterThan(65.0));
      expect(stableRes.dicroticNotchPresent, isTrue);

      final (preCrashEcg, preCrashPpg, preCrashSbp) =
          PphShockAnalyzerService.generateSimulatedDualWaveforms(stage: 2);
      final preCrashRes = await svc.assessDualWaveforms(
        ecgSamples: preCrashEcg,
        ppgSamples: preCrashPpg,
        systolicBp: preCrashSbp, // 106 mmHg (> 100!)
        patientId: 'mother_pph_2',
        autoEscalateUrgent: false,
      );

      expect(preCrashRes.riskTier.isUrgent, isTrue);
      expect(preCrashRes.compensatoryReserveScore, lessThan(35.0));
      expect(preCrashRes.shockIndex, greaterThan(1.0));
    });
  });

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
