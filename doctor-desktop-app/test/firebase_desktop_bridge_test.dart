import 'dart:convert';
import 'package:chiguru_doctor_desktop/core/services/firebase_desktop_bridge.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FirebaseDesktopBridge SSE parser', () {
    test('ignores keep-alive and null payloads', () {
      expect(
        FirebaseDesktopBridge.parseSsePayload(
          eventName: 'keep-alive',
          rawData: 'null',
        ),
        isEmpty,
      );
      expect(
        FirebaseDesktopBridge.parseSsePayload(
          eventName: 'put',
          rawData: '{"path":"/","data":null}',
        ),
        isEmpty,
      );
    });

    test('parses nested district/patient live_alerts put payload', () {
      final raw = jsonEncode({
        'path': '/',
        'data': {
          'thirthahalli_phc': {
            'pat_kavitha': {
              'alert_id': 'fb-sos-99',
              'patient_id': 'pat-kavitha',
              'device_id': 'esp32-99',
              'alert_type': 'PREECLAMPSIA_SOS',
              'risk_score': 92.0,
              'systolic_bp': 166,
              'diastolic_bp': 110,
              'notes': 'SSE push from mobile app',
              'recorded_at': '2026-12-03T10:15:00Z',
            },
          },
        },
      });

      final packets = FirebaseDesktopBridge.parseSsePayload(
        eventName: 'put',
        rawData: raw,
      );

      expect(packets, hasLength(1));
      expect(packets.first.alertId, 'fb-sos-99');
      expect(packets.first.severity, RiskSeverity.critical);
      expect(packets.first.priorityTier, 'P0');
      expect(packets.first.district, 'thirthahalli_phc');
    });

    test('parses direct packet patch payload', () {
      final raw = jsonEncode({
        'path': '/sagara/pat-lakshmi',
        'data': {
          'alert_id': 'fb-high-12',
          'patient_id': 'pat-lakshmi',
          'device_id': 'esp32-44',
          'alert_type': 'SPO2_DROP',
          'risk_score': 64.0,
          'spo2': 91.2,
          'notes': 'SpO2 drop detected',
          'recorded_at': '2026-12-03T10:20:00Z',
        },
      });

      final packets = FirebaseDesktopBridge.parseSsePayload(
        eventName: 'patch',
        rawData: raw,
      );

      expect(packets, hasLength(1));
      expect(packets.first.severity, RiskSeverity.high);
      expect(packets.first.priorityTier, 'P1');
    });

    test('simulates FCM notification cleanly when unconfigured', () async {
      final bridge = FirebaseDesktopBridge();
      addTearDown(bridge.dispose);

      final result = await bridge.sendFcmNotification(
        targetLabel: 'Kavitha Hegde',
        title: 'PHC Alert',
        body: 'Doctor reviewing BP',
      );

      expect(result.success, isTrue);
      expect(result.simulated, isTrue);
      expect(result.messageId, startsWith('sim-fcm-'));
    });
  });
}
