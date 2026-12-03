import 'package:chiguru_app_interface/core/services/ai_gateway_client.dart';
import 'package:chiguru_app_interface/features/voice_triage/services/vernacular_clinical_mapper.dart';
import 'package:chiguru_shared/chiguru_shared.dart';

/// Orchestrates voice-to-symptom triage by running the offline on-device
/// [VernacularClinicalMapper] immediately and optionally enhancing via
/// [AiGatewayClient] when the Chiguru AI Gateway is reachable within 4 seconds.
class VoiceTriageService {
  VoiceTriageService._();
  static final VoiceTriageService instance = VoiceTriageService._();

  /// Synchronous on-device baseline parse (zero latency, works 100% offline).
  VoiceTriageResult parseOffline({
    required String transcript,
    String? preferredLanguage,
    required String patientId,
    String? recordedByUserId,
  }) {
    return VernacularClinicalMapper.parse(
      transcript: transcript,
      preferredLanguage: preferredLanguage,
      patientId: patientId,
      recordedByUserId: recordedByUserId,
    );
  }

  /// Runs offline NLU first, then optionally enhances via [AiGatewayClient]
  /// (`/api/v1/gateway/voice-triage`, 4s timeout). Always falls back to the
  /// on-device result when offline or unreachable.
  Future<VoiceTriageResult> analyzeTranscript({
    required String transcript,
    String? preferredLanguage,
    required String patientId,
    String? recordedByUserId,
    AiGatewayClient? gatewayClient,
  }) async {
    final localResult = parseOffline(
      transcript: transcript,
      preferredLanguage: preferredLanguage,
      patientId: patientId,
      recordedByUserId: recordedByUserId,
    );

    final enhanced = await (gatewayClient ?? AiGatewayClient.instance)
        .enhanceVoiceTriage(
      transcript: transcript,
      languageCode: localResult.detectedLanguage,
      patientId: patientId,
      recordedByUserId: recordedByUserId,
      localFallback: localResult,
    );

    return enhanced ?? localResult;
  }
}
