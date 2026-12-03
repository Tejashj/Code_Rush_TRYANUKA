import 'dart:convert';
import 'dart:io';

import 'package:chiguru_app_interface/features/monitoring/presentation/screens/maternal_monitoring_screen.dart';
import 'package:chiguru_app_interface/features/monitoring/services/esp32_sensor_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String _sampleJson({
  int uptimeMs = 12500,
  int bpm = 76,
  bool bpmValid = true,
  bool leadOff = false,
  int fsrLevel = 0,
  bool fsrPressed = false,
}) =>
    jsonEncode({
      'uptime_ms': uptimeMs,
      'bpm': bpm,
      'bpm_valid': bpmValid,
      'lead_off': leadOff,
      'lo_plus': leadOff ? 1 : 0,
      'lo_minus': 0,
      'ecg_raw': 1950,
      'ecg_signal': 145,
      'fsr_raw': fsrPressed ? 850 : 120,
      'fsr_baseline': 120,
      'fsr_level': fsrLevel,
      'fsr_pressed': fsrPressed,
    });

void main() {
  group('SensorDataModel & Esp32SensorService (10 scenarios)', () {
    test('1 & 2. ESP32 available: no pressure vs pressure detected', () async {
      bool pressed = false;
      final client = MockClient((_) async => http.Response(
            _sampleJson(fsrPressed: pressed, fsrLevel: pressed ? 48 : 0),
            200,
          ));
      final svc = Esp32SensorService(httpClient: client);

      await svc.pollOnce();
      expect(svc.isConnected, isTrue);
      expect(svc.latestData!.fsrPressed, isFalse);
      expect(svc.latestData!.fsrLevel, 0);

      pressed = true;
      await svc.pollOnce();
      expect(svc.latestData!.fsrPressed, isTrue);
      expect(svc.latestData!.fsrLevel, 48);
      svc.dispose();
    });

    test('3. BPM valid and changing', () async {
      int bpm = 76;
      final client = MockClient(
        (_) async => http.Response(_sampleJson(bpm: bpm), 200),
      );
      final svc = Esp32SensorService(httpClient: client);

      await svc.pollOnce();
      expect(svc.latestData!.displayBpmText, '76');

      bpm = 84;
      await svc.pollOnce();
      expect(svc.latestData!.displayBpmText, '84');
      svc.dispose();
    });

    test('4. ECG electrodes disconnected (lead_off: true) hides BPM as --',
        () async {
      final client = MockClient(
        (_) async => http.Response(_sampleJson(bpm: 80, leadOff: true), 200),
      );
      final svc = Esp32SensorService(httpClient: client);

      await svc.pollOnce();
      expect(svc.isConnected, isTrue);
      expect(svc.latestData!.leadOff, isTrue);
      expect(svc.latestData!.isBpmDisplayValid, isFalse);
      expect(svc.latestData!.displayBpmText, '--');
      svc.dispose();
    });

    test('5. Wi-Fi disconnected handles SocketException without fake data',
        () async {
      final client = MockClient(
        (_) async => throw const SocketException('No route to host'),
      );
      final svc = Esp32SensorService(httpClient: client);

      await svc.pollOnce();
      await svc.pollOnce();
      await svc.pollOnce();
      expect(svc.connectionState, Esp32ConnectionState.disconnected);
      expect(svc.latestData, isNull);
      svc.dispose();
    });

    test('6. API request timeout transitions to reconnecting without fake data',
        () async {
      final client = MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 120));
        return http.Response(_sampleJson(), 200);
      });
      final svc = Esp32SensorService(
        httpClient: client,
        requestTimeout: const Duration(milliseconds: 20),
      );

      await svc.pollOnce();
      expect(svc.connectionState, Esp32ConnectionState.reconnecting);
      expect(svc.latestData, isNull);
      expect(svc.lastError, contains('timed out'));
      svc.dispose();
    });

    test('7. Malformed JSON is rejected safely without fake data', () async {
      final client = MockClient(
        (_) async => http.Response('{not_valid_json', 200),
      );
      final svc = Esp32SensorService(httpClient: client);

      await svc.pollOnce();
      expect(svc.latestData, isNull);
      expect(svc.lastError, 'Malformed JSON from ESP32');
      svc.dispose();
    });

    test('8. ESP32 restarting detected when uptime_ms decreases', () async {
      int uptime = 12500;
      final client = MockClient(
        (_) async => http.Response(_sampleJson(uptimeMs: uptime), 200),
      );
      final svc = Esp32SensorService(httpClient: client);

      await svc.pollOnce();
      expect(svc.esp32Restarted, isFalse);

      uptime = 1200;
      await svc.pollOnce();
      expect(svc.esp32Restarted, isTrue);
      svc.dispose();
    });

    test('9. Stale sensor data flagged after > 2 seconds without update',
        () async {
      DateTime now = DateTime.utc(2026, 12, 4, 1, 0, 0);
      final client = MockClient(
        (_) async => http.Response(_sampleJson(), 200),
      );
      final svc = Esp32SensorService(
        httpClient: client,
        clock: () => now,
      );

      await svc.pollOnce();
      expect(svc.isStale, isFalse);

      now = now.add(const Duration(seconds: 3));
      expect(svc.isStale, isTrue);
      svc.dispose();
    });
  });

  group('MaternalMonitoringScreen Widget Tests', () {
    testWidgets(
        'renders live pressure, lead-off state, Wi-Fi prompt, and stops polling on dispose',
        (tester) async {
      String payload = _sampleJson(
        bpm: 78,
        bpmValid: true,
        leadOff: false,
        fsrLevel: 48,
        fsrPressed: true,
      );
      bool failNetwork = false;

      final client = MockClient((_) async {
        if (failNetwork) {
          throw const SocketException('Wi-Fi disconnected');
        }
        return http.Response(payload, 200);
      });

      final svc = Esp32SensorService(
        httpClient: client,
        pollInterval: const Duration(milliseconds: 500),
      );

      await tester.pumpWidget(
        MaterialApp(home: MaternalMonitoringScreen(sensorService: svc)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(svc.isPolling, isTrue);
      expect(find.text('ECG-Derived Heart Rate (Prototype)'), findsOneWidget);
      expect(find.text('78'), findsOneWidget);
      expect(find.text('Pressure detected at sensor location'), findsOneWidget);
      expect(find.text('48%'), findsOneWidget);

      // Simulate electrodes disconnected
      payload = _sampleJson(bpm: 78, leadOff: true, fsrPressed: false);
      await svc.pollOnce();
      await tester.pump();
      expect(find.text('--'), findsOneWidget);
      expect(find.text('Electrodes not detected'), findsOneWidget);
      expect(find.text('No pressure detected'), findsOneWidget);

      // Simulate Wi-Fi disconnected (3 failures -> disconnected)
      failNetwork = true;
      await svc.pollOnce();
      await svc.pollOnce();
      await svc.pollOnce();
      await tester.pump();
      expect(
        find.text(
          'Connect your phone to the FSR-Monitor Wi-Fi network to start monitoring.',
        ),
        findsOneWidget,
      );

      // 10. User leaves the monitoring page -> polling stops cleanly
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      expect(svc.isPolling, isFalse);
      svc.dispose();
    });
  });
}
