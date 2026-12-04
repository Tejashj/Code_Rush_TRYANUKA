import 'dart:convert';

import 'package:chiguru_app_interface/features/cuffless_ptt/presentation/screens/cuffless_ptt_screen.dart';
import 'package:chiguru_app_interface/features/digital_twin/services/user_digital_twin_repository.dart';
import 'package:chiguru_app_interface/features/monitoring/models/esp32_sensor_reading.dart';
import 'package:chiguru_app_interface/features/monitoring/presentation/screens/vitals_monitoring_screen.dart';
import 'package:chiguru_app_interface/features/monitoring/services/esp32_http_polling_service.dart';
import 'package:chiguru_app_interface/features/monitoring/services/kick_labor_telemetry_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('Esp32SensorReading', () {
    test('parses exact ESP32 JSON contract', () {
      final json = <String, dynamic>{
        'uptime_ms': 12500,
        'bpm': 76,
        'bpm_valid': true,
        'lead_off': false,
        'lo_plus': 0,
        'lo_minus': 0,
        'ecg_raw': 1950,
        'ecg_signal': 145,
        'fsr_raw': 850,
        'fsr_baseline': 120,
        'fsr_level': 48,
        'fsr_pressed': true,
      };
      final reading = Esp32SensorReading.fromJson(json);

      expect(reading.uptimeMs, 12500);
      expect(reading.bpm, 76);
      expect(reading.bpmValid, isTrue);
      expect(reading.leadOff, isFalse);
      expect(reading.loPlus, 0);
      expect(reading.loMinus, 0);
      expect(reading.ecgRaw, 1950);
      expect(reading.ecgSignal, 145);
      expect(reading.fsrRaw, 850);
      expect(reading.fsrBaseline, 120);
      expect(reading.fsrLevel, 48);
      expect(reading.fsrPressed, isTrue);
      expect(reading.fsrDelta, 730);
    });
  });

  group('Esp32HttpPollingService', () {
    test('polls http://192.168.4.1/data, backs off on error, and detects stale > 2s',
        () async {
      var now = DateTime(2026, 12, 4, 4, 0, 0);
      var shouldFail = false;

      final client = MockClient((request) async {
        expect(request.url.toString(), 'http://192.168.4.1/data');
        if (shouldFail) {
          return http.Response('timeout', 503);
        }
        return http.Response(
          jsonEncode({
            'uptime_ms': 12500,
            'bpm': 76,
            'bpm_valid': true,
            'lead_off': false,
            'lo_plus': 0,
            'lo_minus': 0,
            'ecg_raw': 1950,
            'ecg_signal': 145,
            'fsr_raw': 850,
            'fsr_baseline': 120,
            'fsr_level': 48,
            'fsr_pressed': true,
          }),
          200,
        );
      });

      final service = Esp32HttpPollingService(
        client: client,
        clock: () => now,
      );

      expect(service.latestReading, isNull);
      expect(service.connectionState, Esp32ConnectionState.disconnected);

      service.startPolling();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(service.connectionState, Esp32ConnectionState.connected);
      expect(service.latestReading?.bpm, 76);
      expect(service.isStale, isFalse);
      expect(service.currentPollDelay, const Duration(milliseconds: 250));

      shouldFail = true;
      await service.pollNow();
      expect(service.consecutiveFailures, 1);
      expect(service.connectionState, Esp32ConnectionState.reconnecting);
      expect(service.currentPollDelay, const Duration(milliseconds: 500));

      await service.pollNow();
      expect(service.consecutiveFailures, 2);
      expect(service.currentPollDelay, const Duration(milliseconds: 1000));

      now = now.add(const Duration(seconds: 3));
      expect(service.isStale, isTrue);

      service.stopPolling();
      service.dispose();
    });
  });

  group('KickLaborTelemetryService', () {
    test('enforces 0% labor intensity when unpressed, detects impulse, and handles lead-off',
        () async {
      final service = KickLaborTelemetryService();
      final t0 = DateTime(2026, 12, 4, 8, 0, 0);

      Esp32SensorReading pkt(
        DateTime ts, {
        required int fsrLevel,
        required bool fsrPressed,
        bool leadOff = false,
      }) {
        return Esp32SensorReading(
          uptimeMs: ts.difference(t0).inMilliseconds,
          bpm: 78,
          bpmValid: !leadOff,
          leadOff: leadOff,
          loPlus: leadOff ? 1 : 0,
          loMinus: 0,
          ecgRaw: 1900,
          ecgSignal: 120,
          fsrRaw: 120 + fsrLevel * 8,
          fsrBaseline: 120,
          fsrLevel: fsrLevel,
          fsrPressed: fsrPressed,
          receivedAt: ts,
        );
      }

      // Unpressed must force laborIntensityPct == 0.0
      await service.ingest(pkt(t0, fsrLevel: 25, fsrPressed: false));
      expect(service.laborIntensityPct, 0.0);

      // Sharp pressure spike -> candidate kick impulse event
      await service.ingest(
        pkt(t0.add(const Duration(milliseconds: 600)),
            fsrLevel: 75, fsrPressed: true),
      );
      expect(service.sessionImpulseCount, 1);
      expect(service.countToTenProgress, 0.1);
      expect(service.laborIntensityPct, greaterThan(0.0));

      // Lead-off clears AI risk score and labels lead-off
      await service.ingest(
        pkt(t0.add(const Duration(seconds: 2)),
            fsrLevel: 0, fsrPressed: false, leadOff: true),
      );
      expect(service.aiRiskScore, isNull);
      expect(service.aiRiskLabel, 'ECG Lead-Off');
    });
  });

  group('UserDigitalTwinRepository', () {
    test('isolates per-user state and updates reactively with attribution',
        () async {
      final repo = UserDigitalTwinRepository.instance;
      await repo.refreshForUser(
        'pat_user_a',
        attribution: "Updated from today's BP (134/86 mmHg) & Weight (+0.9 kg)",
      );
      await repo.refreshForUser(
        'pat_user_b',
        attribution: 'User B baseline check-in',
      );

      final stateA = repo.stateFor('pat_user_a');
      final stateB = repo.stateFor('pat_user_b');
      expect(stateA, isNotNull);
      expect(stateB, isNotNull);
      expect(stateA!.latestChangeAttribution, contains('134/86 mmHg'));
      expect(stateB!.latestChangeAttribution, 'User B baseline check-in');
      expect(repo.fetalStateFor('pat_user_a'), isNotNull);
      expect(repo.fetalStateFor('pat_user_b'), isNotNull);
    });
  });

  testWidgets('MultiSensorScreen and CufflessPttScreen enforce ESP32-only PTT BP',
      (tester) async {
    final mockClient = MockClient((_) async => http.Response('{}', 503));
    final polling = Esp32HttpPollingService(client: mockClient);

    await tester.pumpWidget(
      MaterialApp(
        home: MultiSensorScreen(pollingService: polling),
      ),
    );
    await tester.pump();

    expect(find.text('ECG-Derived Maternal Heart Rate (Prototype)'), findsOneWidget);
    expect(
      find.text('Cuffless PTT Blood Pressure (ESP32 Prototype)'),
      findsOneWidget,
    );
    expect(
      find.text('Connect ESP32 ECG + PPG sensors for cuffless PTT BP'),
      findsOneWidget,
    );
    expect(find.text('No pressure detected'), findsOneWidget);
    expect(find.text('--'), findsNWidgets(2));

    await tester.pumpWidget(
      MaterialApp(
        home: CufflessPttScreen(pollingService: polling),
      ),
    );
    await tester.pump();

    expect(
      find.text('Cuffless PTT Blood Pressure (ESP32 Prototype)'),
      findsNWidgets(2),
    );
    expect(find.text('--'), findsOneWidget);

    polling.dispose();
  });
}
