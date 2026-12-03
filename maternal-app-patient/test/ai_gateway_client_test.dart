import 'dart:convert';

import 'package:chiguru_app_interface/core/services/ai_gateway_client.dart';
import 'package:chiguru_app_interface/core/services/env_config_service.dart';
import 'package:chiguru_app_interface/features/prescription/services/prescription_ocr_service.dart';
import 'package:chiguru_app_interface/features/voice_triage/services/voice_triage_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('EnvConfigService.aiGatewayBaseUrl', () {
    test('uses platform default when unset and honors .env override', () {
      dotenv.testLoad(fileInput: '');
      final expectedDefault =
          (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
              ? 'http://10.0.2.2:8001'
              : 'http://localhost:8001';
      expect(EnvConfigService.aiGatewayBaseUrl, expectedDefault);

      dotenv.testLoad(
        fileInput: 'AI_GATEWAY_BASE_URL=https://gateway.chiguru.in/\n',
      );
      expect(
        EnvConfigService.aiGatewayBaseUrl,
        'https://gateway.chiguru.in',
      );
      dotenv.testLoad(fileInput: '');
    });
  });

  group('AiGatewayClient & VoiceTriageService / PrescriptionOcrService', () {
    test('VoiceTriageService uses gateway enhancement when reachable',
        () async {
      final mockHttp = MockClient((request) async {
        expect(request.url.path, '/api/v1/gateway/voice-triage');
        return http.Response(
          jsonEncode({
            'transcript': 'ತಲೆನೋವು ಮತ್ತು ಮಸುಕು ದೃಷ್ಟಿ',
            'detected_language': 'kn',
            'extracted_symptoms': {
              'headache': true,
              'blurred_vision': true,
              'gateway_enhanced': true,
            },
            'urgency_level': 'critical',
            'triggered_sos': true,
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final client = AiGatewayClient(
        httpClient: mockHttp,
        baseUrlOverride: 'http://localhost:8001',
      );

      final result = await VoiceTriageService.instance.analyzeTranscript(
        transcript: 'ತಲೆನೋವು ಮತ್ತು ಮಸುಕು ದೃಷ್ಟಿ',
        preferredLanguage: 'kn',
        patientId: 'pat_lakshmi_bai',
        gatewayClient: client,
      );

      expect(result.detectedLanguage, 'kn');
      expect(result.urgencyLevel, RiskSeverity.critical);
      expect(result.triggeredSos, isTrue);
      expect(result.extractedSymptoms['gateway_enhanced'], isTrue);
    });

    test('VoiceTriageService falls back to on-device rules on timeout',
        () async {
      final slowHttp = MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 120));
        return http.Response('{}', 200);
      });

      final client = AiGatewayClient(
        httpClient: slowHttp,
        baseUrlOverride: 'http://localhost:8001',
        timeout: const Duration(milliseconds: 20),
      );

      final result = await VoiceTriageService.instance.analyzeTranscript(
        transcript: 'ತಲೆನೋವು ಮತ್ತು ಮಸುಕು ದೃಷ್ಟಿ',
        preferredLanguage: 'kn',
        patientId: 'pat_lakshmi_bai',
        gatewayClient: client,
      );

      expect(result.detectedLanguage, 'kn');
      expect(result.urgencyLevel, RiskSeverity.critical);
      expect(result.triggeredSos, isTrue);
    });

    test('PrescriptionOcrService parses gateway response and falls back on 503',
        () async {
      final okHttp = MockClient((request) async {
        expect(request.url.path, '/api/v1/ocr/parse-clinical-doc');
        return http.Response(
          jsonEncode({
            'medications': [
              {
                'name': 'Labetalol 100mg',
                'usage': 'BP management',
                'pregnancy_safety': 'Safe first-line antihypertensive',
              }
            ],
            'general_advice': 'Monitor BP twice daily.',
          }),
          200,
        );
      });

      final okClient = AiGatewayClient(
        httpClient: okHttp,
        baseUrlOverride: 'http://localhost:8001',
      );
      final parsed = await PrescriptionOcrService.instance.tryGatewayParse(
        'Tab Labetalol 100mg BD',
        patientId: 'pat_lakshmi_bai',
        gatewayClient: okClient,
      );
      expect(parsed, isNotNull);
      expect((parsed!['medications'] as List).length, 1);

      final errHttp = MockClient((_) async => http.Response('offline', 503));
      final errClient = AiGatewayClient(
        httpClient: errHttp,
        baseUrlOverride: 'http://localhost:8001',
      );
      final fallbackNull =
          await PrescriptionOcrService.instance.tryGatewayParse(
        'Tab Labetalol 100mg BD',
        gatewayClient: errClient,
      );
      expect(fallbackNull, isNull);
    });
  });
}
