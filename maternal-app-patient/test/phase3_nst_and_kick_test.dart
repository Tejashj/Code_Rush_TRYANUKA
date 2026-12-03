import 'package:chiguru_app_interface/features/doppler_nst/services/doppler_nst_analyzer_service.dart';
import 'package:chiguru_app_interface/features/kick_contraction/services/kick_contraction_monitor_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DopplerNstAnalyzerService', () {
    test('separates fetal reactive acceleration from maternal whoosh', () async {
      final env = DopplerNstAnalyzerService.generateSimulatedEnvelope(
        scenario: 'reactive',
      );
      final res = await DopplerNstAnalyzerService.instance.analyzeEnvelope(
        env,
        patientId: 'mother_nst_1',
        isSimulatedSource: true,
      );

      expect(res.baselineFhrBpm, inInclusiveRange(120.0, 165.0));
      expect(res.accelerationsCount, greaterThanOrEqualTo(1));
      expect(res.decelerationsCount, 0);
      expect(res.nstClassification, NstClassification.reactive);
    });

    test('flags deceleration_alert on fetal bradycardia / late decel', () async {
      final env = DopplerNstAnalyzerService.generateSimulatedEnvelope(
        scenario: 'deceleration',
      );
      final res = await DopplerNstAnalyzerService.instance.analyzeEnvelope(
        env,
        patientId: 'mother_nst_2',
        isSimulatedSource: true,
      );

      expect(res.nstClassification, NstClassification.decelerationAlert);
      expect(res.baselineFhrBpm, lessThan(115.0));
    });
  });

  group('KickContractionMonitorService', () {
    test('distinguishes fetal kick, uterine contraction, and maternal walk', () async {
      final svc = KickContractionMonitorService.instance;

      final kickWin = KickContractionMonitorService.generateSimulatedWindow(
        eventType: AbdominalMotionClass.fetalKick,
      );
      final walkWin = KickContractionMonitorService.generateSimulatedWindow(
        eventType: AbdominalMotionClass.maternalMotion,
      );
      final contWin = KickContractionMonitorService.generateSimulatedWindow(
        eventType: AbdominalMotionClass.uterineContraction,
      );

      expect(await svc.classifyWindow(kickWin), AbdominalMotionClass.fetalKick);
      expect(
        await svc.classifyWindow(walkWin),
        AbdominalMotionClass.maternalMotion,
      );
      expect(
        await svc.classifyWindow(contWin),
        AbdominalMotionClass.uterineContraction,
      );
    });

    test('infers active_labor when contractions are <= 5 min apart and flags <10 kicks in 2h', () {
      final now = DateTime.now().toUtc();
      final log = KickContractionMonitorService.instance.buildSessionLog(
        patientId: 'mother_kc_1',
        sessionStart: now.subtract(const Duration(minutes: 125)),
        durationMinutes: 125.0,
        fetalKickCount: 6,
        contractionTimestamps: [
          now.subtract(const Duration(minutes: 12)),
          now.subtract(const Duration(minutes: 8)),
          now.subtract(const Duration(minutes: 4)),
          now,
        ],
      );

      expect(log.laborStageInference, LaborStageInference.activeLabor);
      expect(log.avgContractionIntervalSec, closeTo(240.0, 5.0));
      expect(log.reducedMovementAlert, isTrue);
    });
  });
}
