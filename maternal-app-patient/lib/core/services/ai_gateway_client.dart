import 'dart:async';
import 'dart:convert';

import 'package:chiguru_app_interface/core/services/env_config_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Lightweight HTTP client for optional online enhancement via the Chiguru
/// AI Gateway (`/api/v1/gateway/voice-triage` and `/api/v1/ocr/parse-clinical-doc`).
///
/// Uses a strict 4-second timeout and returns `null` immediately on any
/// network error, timeout, or non-2xx response so callers fall back
/// seamlessly to on-device TFLite / DSP / rule engines.
class AiGatewayClient {
  AiGatewayClient({
    http.Client? httpClient,
    String? baseUrlOverride,
    this.timeout = requestTimeout,
  })  : _httpClient = httpClient ?? http.Client(),
        _baseUrlOverride = baseUrlOverride;

  static final AiGatewayClient instance = AiGatewayClient();
  static const Duration requestTimeout = Duration(seconds: 4);

  final http.Client _httpClient;
  final String? _baseUrlOverride;
  final Duration timeout;

  String get baseUrl {
    final override = _baseUrlOverride?.trim();
    if (override != null && override.isNotEmpty) {
      return override.endsWith('/')
          ? override.substring(0, override.length - 1)
          : override;
    }
    return EnvConfigService.aiGatewayBaseUrl;
  }

  /// Calls `/api/v1/gateway/voice-triage` with a 4-second timeout.
  /// Returns `null` when offline, timed out, or unreachable.
  Future<VoiceTriageResult?> enhanceVoiceTriage({
    required String transcript,
    required String languageCode,
    required String patientId,
    String? recordedByUserId,
    VoiceTriageResult? localFallback,
  }) async {
    final trimmed = transcript.trim();
    if (trimmed.isEmpty) return null;

    try {
      final uri = Uri.parse('$baseUrl/api/v1/gateway/voice-triage');
      final response = await _httpClient
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'transcript': trimmed,
              'language': languageCode,
              'patient_id': patientId,
              if (recordedByUserId != null)
                'recorded_by_user_id': recordedByUserId,
            }),
          )
          .timeout(timeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) return null;

      final normalized = <String, dynamic>{
        'transcript': decoded['transcript'] ?? trimmed,
        'detected_language': decoded['detected_language'] ??
            decoded['detectedLanguage'] ??
            languageCode,
        'extracted_symptoms': decoded['extracted_symptoms'] ??
            decoded['extractedSymptoms'] ??
            localFallback?.extractedSymptoms ??
            const <String, dynamic>{},
        'urgency_level': decoded['urgency_level'] ??
            decoded['urgencyLevel'] ??
            localFallback?.urgencyLevel.name ??
            RiskSeverity.low.name,
        'triggered_sos': decoded['triggered_sos'] ??
            decoded['triggeredSos'] ??
            localFallback?.triggeredSos ??
            false,
        if (decoded['auto_filled_checkin'] != null ||
            decoded['autoFilledCheckin'] != null)
          'auto_filled_checkin':
              decoded['auto_filled_checkin'] ?? decoded['autoFilledCheckin']
        else if (localFallback?.autoFilledCheckin != null)
          'auto_filled_checkin': localFallback!.autoFilledCheckin!.toJson(),
      };

      return VoiceTriageResult.fromJson(normalized);
    } catch (e) {
      debugPrint('AiGatewayClient voice-triage offline fallback: $e');
      return null;
    }
  }

  /// Calls `/api/v1/ocr/parse-clinical-doc` with a 4-second timeout.
  /// Returns `null` when offline, timed out, or unreachable.
  Future<Map<String, dynamic>?> parseClinicalDocument({
    required String extractedText,
    String documentType = 'prescription',
    String? patientId,
  }) async {
    final trimmed = extractedText.trim();
    if (trimmed.isEmpty) return null;

    try {
      final uri = Uri.parse('$baseUrl/api/v1/ocr/parse-clinical-doc');
      final response = await _httpClient
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'extracted_text': trimmed,
              'document_type': documentType,
              if (patientId != null) 'patient_id': patientId,
            }),
          )
          .timeout(timeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) return null;
      return decoded;
    } catch (e) {
      debugPrint('AiGatewayClient ocr/parse-clinical-doc offline fallback: $e');
      return null;
    }
  }
}
