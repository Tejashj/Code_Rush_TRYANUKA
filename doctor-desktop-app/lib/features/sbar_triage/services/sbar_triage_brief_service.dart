import 'dart:convert';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:dio/dio.dart';
import '../../../core/config/env_config.dart';
import '../../digital_twin_inspector/models/hr_anomaly_alert.dart';
import '../../inspector/providers/inspector_providers.dart';
import '../models/sbar_triage_brief.dart';

/// Generates guardrailed 4-line SBAR clinical triage briefs using Gemini or Groq
/// JSON-mode REST APIs, with a deterministic offline rule-based fallback.
class SbarTriageBriefService {
  static const String defaultDisclaimer =
      'Decision-support brief only — not an autonomous diagnosis. '
      'Confirm with physical exam and PHC Obstetrician review.';

  final Dio _dio;

  SbarTriageBriefService({Dio? dio}) : _dio = dio ?? Dio();

  Future<SbarTriageBrief> generateBrief({
    required PatientClinicalBundle bundle,
    required DigitalTwinForecast? forecast,
    required List<HrAnomalyAlert> hrAnomalies,
    required List<VoiceTriageResult> voiceLogs,
    bool allowRemoteLlm = true,
  }) async {
    if (allowRemoteLlm) {
      if (EnvConfig.hasGeminiConfig) {
        final gemini = await _tryGemini(
          bundle: bundle,
          forecast: forecast,
          hrAnomalies: hrAnomalies,
          voiceLogs: voiceLogs,
        );
        if (gemini != null) return gemini;
      }
      if (EnvConfig.hasGroqConfig) {
        final groq = await _tryGroq(
          bundle: bundle,
          forecast: forecast,
          hrAnomalies: hrAnomalies,
          voiceLogs: voiceLogs,
        );
        if (groq != null) return groq;
      }
    }

    return buildRuleBasedBrief(
      bundle: bundle,
      forecast: forecast,
      hrAnomalies: hrAnomalies,
      voiceLogs: voiceLogs,
    );
  }

  Future<SbarTriageBrief?> _tryGemini({
    required PatientClinicalBundle bundle,
    required DigitalTwinForecast? forecast,
    required List<HrAnomalyAlert> hrAnomalies,
    required List<VoiceTriageResult> voiceLogs,
  }) async {
    try {
      final url =
          '${EnvConfig.geminiBaseUrl}/${EnvConfig.geminiModel}:generateContent?key=${EnvConfig.geminiApiKey}';
      final prompt = _buildPrompt(
        bundle: bundle,
        forecast: forecast,
        hrAnomalies: hrAnomalies,
        voiceLogs: voiceLogs,
      );

      final response = await _dio.post<Map<String, dynamic>>(
        url,
        data: {
          'contents': [
            {
              'parts': [
                {'text': prompt},
              ],
            },
          ],
          'generationConfig': {
            'responseMimeType': 'application/json',
            'temperature': 0.2,
          },
        },
        options: Options(sendTimeout: const Duration(seconds: 10)),
      );

      final candidates = response.data?['candidates'] as List?;
      final text = candidates?.first?['content']?['parts']?.first?['text']?.toString();
      if (text == null || text.isEmpty) return null;

      return _parseLlmJson(
        patientId: bundle.summary.profile.id,
        rawJson: text,
        sourceLabel: 'Gemini JSON',
      );
    } catch (_) {
      return null;
    }
  }

  Future<SbarTriageBrief?> _tryGroq({
    required PatientClinicalBundle bundle,
    required DigitalTwinForecast? forecast,
    required List<HrAnomalyAlert> hrAnomalies,
    required List<VoiceTriageResult> voiceLogs,
  }) async {
    try {
      final prompt = _buildPrompt(
        bundle: bundle,
        forecast: forecast,
        hrAnomalies: hrAnomalies,
        voiceLogs: voiceLogs,
      );

      final response = await _dio.post<Map<String, dynamic>>(
        'https://api.groq.com/openai/v1/chat/completions',
        data: {
          'model': EnvConfig.groqModel,
          'temperature': 0.2,
          'response_format': {'type': 'json_object'},
          'messages': [
            {
              'role': 'system',
              'content':
                  'You are a maternal obstetric triage assistant. Output strict JSON with keys situation, background, assessment, recommendation.',
            },
            {'role': 'user', 'content': prompt},
          ],
        },
        options: Options(
          headers: {'Authorization': 'Bearer ${EnvConfig.groqApiKey}'},
          sendTimeout: const Duration(seconds: 10),
        ),
      );

      final choices = response.data?['choices'] as List?;
      final content = choices?.first?['message']?['content']?.toString();
      if (content == null || content.isEmpty) return null;

      return _parseLlmJson(
        patientId: bundle.summary.profile.id,
        rawJson: content,
        sourceLabel: 'Groq JSON',
      );
    } catch (_) {
      return null;
    }
  }

  SbarTriageBrief? _parseLlmJson({
    required String patientId,
    required String rawJson,
    required String sourceLabel,
  }) {
    try {
      final cleaned = rawJson
          .replaceAll(RegExp(r'^```json\s*'), '')
          .replaceAll(RegExp(r'```$'), '')
          .trim();
      final decoded = jsonDecode(cleaned) as Map<String, dynamic>;
      final s = decoded['situation']?.toString().trim() ?? '';
      final b = decoded['background']?.toString().trim() ?? '';
      final a = decoded['assessment']?.toString().trim() ?? '';
      final r = decoded['recommendation']?.toString().trim() ?? '';
      if (s.isEmpty || b.isEmpty || a.isEmpty || r.isEmpty) return null;

      return SbarTriageBrief(
        patientId: patientId,
        situation: s,
        background: b,
        assessment: a,
        recommendation: r,
        disclaimer: defaultDisclaimer,
        sourceLabel: sourceLabel,
        generatedAt: DateTime.now().toUtc(),
      );
    } catch (_) {
      return null;
    }
  }

  String _buildPrompt({
    required PatientClinicalBundle bundle,
    required DigitalTwinForecast? forecast,
    required List<HrAnomalyAlert> hrAnomalies,
    required List<VoiceTriageResult> voiceLogs,
  }) {
    final latestV = bundle.vitalsHistory.isNotEmpty ? bundle.vitalsHistory.last : null;
    final latestEpds = bundle.epdsHistory.isNotEmpty ? bundle.epdsHistory.last : null;
    final latestSubj =
        bundle.subjectiveCheckins.isNotEmpty ? bundle.subjectiveCheckins.first : null;
    final latestRx = bundle.prescriptions.isNotEmpty ? bundle.prescriptions.first : null;
    final latestVoice = voiceLogs.isNotEmpty ? voiceLogs.first : null;
    final latestHr = hrAnomalies.isNotEmpty ? hrAnomalies.first : null;

    final contextMap = {
      'patient': bundle.summary.profile.fullName,
      'gestational_week': bundle.summary.gestationalWeek,
      'phc': bundle.summary.phcCenter,
      'asha_worker': bundle.summary.ashaWorkerName,
      'latest_vitals': latestV?.toJson(),
      'digital_twin_forecast': forecast?.toJson(),
      'hr_anomaly_agent': latestHr?.summary,
      'latest_epds': latestEpds?.toJson(),
      'latest_subjective': latestSubj?.toJson(),
      'latest_voice_triage': latestVoice?.toJson(),
      'latest_prescription': latestRx?.toJson(),
    };

    return '''
Summarize this maternal patient dossier into a concise 4-line clinical SBAR JSON object.
Use non-diagnostic phrasing ("Evaluate for...", "Order...", "Verify...").
Keys required: "situation", "background", "assessment", "recommendation" (each 1 concise sentence).
Context: ${jsonEncode(contextMap)}
''';
  }

  /// Deterministic rule-based offline SBAR generator for zero-connectivity PHCs.
  SbarTriageBrief buildRuleBasedBrief({
    required PatientClinicalBundle bundle,
    required DigitalTwinForecast? forecast,
    required List<HrAnomalyAlert> hrAnomalies,
    required List<VoiceTriageResult> voiceLogs,
  }) {
    final s = bundle.summary;
    final latestV = bundle.vitalsHistory.isNotEmpty ? bundle.vitalsHistory.last : null;
    final latestEpds = bundle.epdsHistory.isNotEmpty ? bundle.epdsHistory.last : null;
    final latestSubj =
        bundle.subjectiveCheckins.isNotEmpty ? bundle.subjectiveCheckins.first : null;
    final latestRx = bundle.prescriptions.isNotEmpty ? bundle.prescriptions.first : null;
    final latestHr = hrAnomalies.isNotEmpty ? hrAnomalies.first : null;
    final latestVoice = voiceLogs.isNotEmpty ? voiceLogs.first : null;

    final tier = s.riskSeverity.priorityTier;
    final bpText = latestV != null
        ? '${latestV.systolicBp.round()}/${latestV.diastolicBp.round()} mmHg'
        : 'BP pending';
    final trigger = latestVoice?.triggeredSos == true
        ? 'vernacular SOS voice report'
        : (latestEpds?.isEmergencyLocked == true
            ? 'EPDS emergency lock (${latestEpds!.totalScore}/30)'
            : (forecast != null && forecast.bpDriftDelta >= 12
                ? '+${forecast.bpDriftDelta.round()} mmHg systolic drift ($bpText)'
                : 'multimodal vitals telemetry ($bpText)'));

    final situation =
        '$tier Alert for ${s.profile.fullName} (W${s.gestationalWeek}, ${s.phcCenter}) triggered by $trigger.';

    final baselineText = forecast != null
        ? '${forecast.personalBpBaselineSystolic.round()}/${forecast.personalBpBaselineDiastolic.round()} mmHg'
        : 'baseline pending';
    final hbText =
        latestV != null ? '${latestV.hemoglobin.toStringAsFixed(1)} g/dL' : 'N/A';
    final rxFlag = latestRx != null && latestRx.severity != RiskSeverity.low
        ? ' • Rx flag: ${latestRx.extractedText}'
        : '';
    final background =
        'Personal BP baseline $baselineText, Hb $hbText, ASHA: ${s.ashaWorkerName}$rxFlag.';

    final twinText = forecast != null
        ? '72h Twin Risk: Preeclampsia ${forecast.preeclampsiaRisk72h.round()}% / Preterm ${forecast.pretermRisk72h.round()}% (${forecast.activeModalityCount}/${forecast.totalModalityCount} sensors)'
        : 'Digital Twin trajectory pending';
    final hrText = latestHr != null
        ? ' • ${latestHr.anomalyType} (${latestHr.heartRateBpm.round()} bpm, Z=${latestHr.zScore.toStringAsFixed(1)})'
        : '';
    final subjText = latestSubj != null && latestSubj.hasScotoma
        ? ' • Visual scotoma + ${latestSubj.pittingEdemaDepth} edema'
        : '';
    final assessment = '$twinText$hrText$subjText.';

    final actions = <String>[];
    if ((latestV?.systolicBp ?? 0) >= 140 || (forecast?.preeclampsiaRisk72h ?? 0) >= 60) {
      actions.add('Order 24h urine protein & repeat BP in 30 min');
    }
    if ((forecast?.preeclampsiaRisk72h ?? 0) >= 80 || (latestV?.systolicBp ?? 0) >= 160) {
      actions.add('verify MgSO4 readiness & PHC referral transport');
    }
    if ((latestV?.spO2 ?? 100) < 94) {
      actions.add('initiate pulse-ox & O2 stabilization check');
    }
    if (latestEpds?.isEmergencyLocked == true) {
      actions.add('conduct immediate clinician tele-counseling & ASHA home safety check');
    }
    if (latestRx != null && latestRx.severity == RiskSeverity.high) {
      actions.add('reconcile contraindicated NSAID/medication');
    }
    if (actions.isEmpty) {
      actions.add('Continue routine ANC monitoring and ASHA 48h check-in');
    }

    return SbarTriageBrief(
      patientId: s.profile.id,
      situation: situation,
      background: background,
      assessment: assessment,
      recommendation: '${actions.join('; ')}.',
      disclaimer: defaultDisclaimer,
      sourceLabel: 'Offline Clinical Rules',
      generatedAt: DateTime.now().toUtc(),
    );
  }
}
