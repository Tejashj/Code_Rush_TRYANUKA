import 'dart:async';

import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/medmesh_integration_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/core/bridge/biometric_stream_manager.dart';
import 'package:chiguru_app_interface/features/subjective_vitals/core/database/schemas.dart';
import 'package:chiguru_app_interface/features/voice_triage/platform/voice_triage_bridge.dart';
import 'package:chiguru_app_interface/features/voice_triage/services/voice_triage_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

/// Opens the offline Kannada / Hindi / English Voice-to-Symptom Triage modal sheet.
Future<VoiceTriageResult?> showVoiceTriageSheet(
  BuildContext context, {
  ValueChanged<VoiceTriageResult>? onCheckinSaved,
}) {
  return showModalBottomSheet<VoiceTriageResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => VoiceTriageSheet(onCheckinSaved: onCheckinSaved),
  );
}

class VoiceTriageSheet extends StatefulWidget {
  final ValueChanged<VoiceTriageResult>? onCheckinSaved;

  const VoiceTriageSheet({super.key, this.onCheckinSaved});

  @override
  State<VoiceTriageSheet> createState() => _VoiceTriageSheetState();
}

class _VoiceTriageSheetState extends State<VoiceTriageSheet>
    with SingleTickerProviderStateMixin {
  final VoiceTriageBridge _bridge = VoiceTriageBridge();
  final TextEditingController _transcriptController = TextEditingController();
  late final AnimationController _waveController;

  String _selectedLang = 'kn';
  bool _isListening = false;
  bool _saving = false;
  String? _statusNote;
  VoiceTriageResult? _parsedResult;

  static const Map<String, List<String>> _quickSamples = {
    'kn': [
      'ತಲೆನೋವು ಮತ್ತು ಮಸುಕು ದೃಷ್ಟಿ',
      'ಕಾಲು ಊತ ಮತ್ತು ಉಸಿರಾಟದ ತೊಂದರೆ',
      'ರಕ್ತಸ್ರಾವ ಆಗುತ್ತಿದೆ',
      'ಮಗುವಿನ ಚಲನೆ ಕಡಿಮೆ',
    ],
    'hi': [
      'सिर दर्द और धुंधली दृष्टि',
      'पैर में सूजन और सांस फूलना',
      'रक्तस्राव हो रहा है',
      'बच्चे की हलचल कम है',
    ],
    'en': [
      'Severe headache and blurred vision',
      'Swelling in legs and shortness of breath',
      'Bleeding and abdominal pain',
      'Reduced fetal movement today',
    ],
  };

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _transcriptController.addListener(_reparse);
  }

  @override
  void dispose() {
    _bridge.stopListening();
    _waveController.dispose();
    _transcriptController.dispose();
    super.dispose();
  }

  void _reparse() {
    final text = _transcriptController.text.trim();
    if (text.isEmpty) {
      setState(() => _parsedResult = null);
      return;
    }
    final patientId = LocalAuthService.effectivePatientId ?? 'local_patient';
    final result = VoiceTriageService.instance.parseOffline(
      transcript: text,
      preferredLanguage: _selectedLang,
      patientId: patientId,
      recordedByUserId: LocalAuthService.currentUserId,
    );
    setState(() {
      _parsedResult = result;
      _selectedLang = result.detectedLanguage;
    });

    unawaited(_enhanceWithGateway(text, patientId));
  }

  Future<void> _enhanceWithGateway(String text, String patientId) async {
    final enhanced = await VoiceTriageService.instance.analyzeTranscript(
      transcript: text,
      preferredLanguage: _selectedLang,
      patientId: patientId,
      recordedByUserId: LocalAuthService.currentUserId,
    );
    if (!mounted || _transcriptController.text.trim() != text) return;
    setState(() {
      _parsedResult = enhanced;
      _selectedLang = enhanced.detectedLanguage;
    });
  }

  Future<void> _toggleMic() async {
    if (_isListening) {
      await _bridge.stopListening();
      _waveController.stop();
      setState(() => _isListening = false);
      return;
    }

    setState(() {
      _isListening = true;
      _statusNote = 'Listening (${_selectedLang.toUpperCase()})...';
    });
    _waveController.repeat(reverse: true);

    final started = await _bridge.startListening(
      languageCode: _selectedLang,
      onTranscript: (text, _) {
        if (!mounted) return;
        _transcriptController.text = text;
        _transcriptController.selection = TextSelection.fromPosition(
          TextPosition(offset: _transcriptController.text.length),
        );
      },
      onError: (msg) {
        if (!mounted) return;
        setState(() => _statusNote = msg);
      },
    );

    if (!started && mounted) {
      _waveController.stop();
      setState(() => _isListening = false);
    }
  }

  Future<void> _saveToCheckin() async {
    final result = _parsedResult;
    if (result == null || _saving) return;

    setState(() => _saving = true);
    final checkin = result.autoFilledCheckin;
    final streamManager = BiometricStreamManager();

    if (checkin != null) {
      final headache = switch (checkin.headacheLocation) {
        'baseOfNeck' => HeadacheLocation.baseOfNeck,
        'forehead' => HeadacheLocation.forehead,
        _ => HeadacheLocation.none,
      };
      final edema = switch (checkin.pittingEdemaDepth) {
        'severe8mm' => PittingDepth.severe8mm,
        'moderate4mm' => PittingDepth.moderate4mm,
        'mild2mm' => PittingDepth.mild2mm,
        _ => PittingDepth.none,
      };
      final bpCategory = switch (result.urgencyLevel) {
        RiskSeverity.critical => BPRiskCategory.critical,
        RiskSeverity.high => BPRiskCategory.severe,
        RiskSeverity.moderate => BPRiskCategory.elevated,
        RiskSeverity.low => BPRiskCategory.normal,
      };

      await streamManager.submitSensory(
        visualField: const [],
        headacheLocation: headache,
        airHungerScore: checkin.airHungerScore,
      );
      await streamManager.submitVisionBP(
        blurSeverity: checkin.blurSeverity,
        hasScotoma: checkin.hasScotoma,
        scotomaCount: checkin.scotomaCount,
        photopsiaIntensity: checkin.photopsiaIntensity,
        diplopiaPresent: checkin.diplopiaPresent,
        onsetDurationMinutes: checkin.onsetDurationMinutes,
        risk: bpCategory,
        estimatedSystolic: checkin.estimatedSystolic,
        estimatedDiastolic: checkin.estimatedDiastolic,
      );
      await streamManager.submitEdema(depth: edema);
      unawaited(SupabaseClinicalSyncService.instance.syncSubjectiveCheckin(checkin));
    }

    unawaited(SupabaseClinicalSyncService.instance.syncVoiceTriageResult(result));

    if (result.triggeredSos) {
      final packet = MedMeshEmergencyPacket(
        alertId: 'vt_sos_${DateTime.now().millisecondsSinceEpoch}',
        patientId: result.patientId,
        recordedByUserId: LocalAuthService.currentUserId,
        deviceId: 'voice_triage_${result.detectedLanguage}',
        alertType: 'VOICE_TRIAGE_P0_SOS',
        riskScore: 94.0,
        severity: RiskSeverity.critical,
        priorityTier: 'P0',
        systolicBp: checkin?.estimatedSystolic.toDouble(),
        diastolicBp: checkin?.estimatedDiastolic.toDouble(),
        notes: 'Voice Triage (${result.detectedLanguage}): ${result.transcript}',
        recordedAt: result.recordedAt,
      );
      unawaited(FirebaseSyncService.instance.broadcastLiveAlert(packet));
      unawaited(
        MedMeshIntegrationService.instance.sendOfflineSosAlert(
          alertType: 'VOICE_TRIAGE_P0_SOS',
          message: result.transcript,
        ),
      );
    }

    if (!mounted) return;
    setState(() => _saving = false);
    widget.onCheckinSaved?.call(result);
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final parsed = _parsedResult;
    final urgencyColor = switch (parsed?.urgencyLevel) {
      RiskSeverity.critical => Colors.red.shade700,
      RiskSeverity.high => Colors.deepOrange,
      RiskSeverity.moderate => Colors.amber.shade800,
      _ => AppColors.tealAccent,
    };

    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.record_voice_over_rounded,
                    color: AppColors.primary),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Offline Vernacular Voice Triage',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Language selector
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'kn', label: Text('ಕನ್ನಡ')),
                ButtonSegment(value: 'hi', label: Text('हिंदी')),
                ButtonSegment(value: 'en', label: Text('English')),
              ],
              selected: {_selectedLang},
              onSelectionChanged: (s) {
                setState(() => _selectedLang = s.first);
                _reparse();
              },
            ),
            const SizedBox(height: 14),
            // Animated Mic + Waveform bar
            Row(
              children: [
                GestureDetector(
                  onTap: _toggleMic,
                  child: AnimatedBuilder(
                    animation: _waveController,
                    builder: (_, __) {
                      final scale = _isListening
                          ? 1.0 + 0.14 * _waveController.value
                          : 1.0;
                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _isListening
                                ? Colors.red.shade600
                                : AppColors.primary,
                          ),
                          child: Icon(
                            _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isListening
                            ? 'Recording / Capturing Speech...'
                            : 'Tap Mic to Speak (or type/tap phrase)',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (_statusNote != null)
                        Text(
                          _statusNote!,
                          style: const TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _transcriptController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: _selectedLang == 'kn'
                    ? 'ಉದಾ: ತಲೆನೋವು ಮತ್ತು ಮಸುಕು ದೃಷ್ಟಿ...'
                    : _selectedLang == 'hi'
                        ? 'उदा: सिर दर्द और धुंधली दृष्टि...'
                        : 'e.g. Severe headache and blurred vision...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: (_quickSamples[_selectedLang] ?? _quickSamples['en']!)
                  .map(
                    (sample) => ActionChip(
                      label: Text(sample, style: const TextStyle(fontSize: 12)),
                      onPressed: () {
                        _transcriptController.text = sample;
                      },
                    ),
                  )
                  .toList(),
            ),
            if (parsed != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: urgencyColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: urgencyColor.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: urgencyColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${parsed.urgencyLevel.priorityTier} • ${parsed.urgencyLevel.displayLabel}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Lang: ${parsed.detectedLanguage.toUpperCase()}',
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (parsed.extractedSymptoms.isEmpty)
                      const Text(
                        'No high-risk clinical keywords matched yet.',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      )
                    else
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: parsed.extractedSymptoms.entries
                            .map(
                              (e) => Chip(
                                label: Text(
                                  '${e.key}: ${e.value}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                            )
                            .toList(),
                      ),
                    if (parsed.triggeredSos) ...[
                      const SizedBox(height: 6),
                      Text(
                        'RED FLAG DETECTED: Saving will trigger automatic MedMesh + Firebase P0 SOS escalation.',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade800,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: parsed == null || _saving ? null : _saveToCheckin,
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_circle_outline_rounded),
              label: Text(
                parsed?.triggeredSos == true
                    ? 'Save to Check-in & Trigger P0 SOS'
                    : 'Save to Check-in',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: parsed?.triggeredSos == true
                    ? Colors.red.shade700
                    : AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
