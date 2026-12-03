import 'package:chiguru_app_interface/core/services/teammate1_esp32_bridge.dart';
import 'package:chiguru_app_interface/features/doppler_nst/services/doppler_nst_analyzer_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Teammate1Esp32Bridge', () {
    test('parses Teammate 1 JSON frame and routes BPM + doppler_waveform downstream', () async {
      SharedPreferences.setMockInitialValues({});
      final bridge = Teammate1Esp32Bridge.instance;

      final dopplerEnv = DopplerNstAnalyzerService.generateSimulatedEnvelope(
        scenario: 'reactive',
      );
      final frame = await bridge.parseAndRouteFrame({
        'patient_id': 'mother_esp32_1',
        'device_id': 'esp32_s3_01',
        'bpm': 86.0,
        'rr_interval_ms': 698,
        'signal_quality': 0.93,
        'pulse_waveform': [0.1, 0.8, 0.4, 0.2],
        'doppler_waveform': dopplerEnv,
        'is_simulated_doppler': true,
      });

      expect(frame.patientId, 'mother_esp32_1');
      expect(frame.bpm, 86.0);
      expect(frame.isSimulatedDoppler, isTrue);
      expect(bridge.latestFrameNotifier.value, isNotNull);
      expect(bridge.latestNstNotifier.value, isNotNull);
      expect(bridge.offlinePendingCountNotifier.value, greaterThanOrEqualTo(1));

      final flushed = await bridge.flushOfflineQueueNow();
      expect(flushed, greaterThanOrEqualTo(1));
      expect(bridge.offlinePendingCountNotifier.value, 0);
    });
  });
}
