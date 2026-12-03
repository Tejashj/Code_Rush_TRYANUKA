import 'package:chiguru_shared/chiguru_shared.dart';

/// Offline Kannada, Hindi, and English clinical NLU mapper that converts
/// vernacular symptom speech/text into a structured [SubjectiveCheckin]
/// and calculates immediate triage severity + P0 SOS escalation flags.
class VernacularClinicalMapper {
  VernacularClinicalMapper._();

  static String detectLanguage(String text, {String? preferredLanguage}) {
    if (RegExp(r'[\u0C80-\u0CFF]').hasMatch(text)) return 'kn';
    if (RegExp(r'[\u0900-\u097F]').hasMatch(text)) return 'hi';

    final lower = text.toLowerCase();
    const knPhonetic = [
      'talanovu',
      'tale novu',
      'masuku',
      'oota',
      'kaalu',
      'raktasrava',
      'magu',
      'usirata',
      'hotte',
    ];
    for (final w in knPhonetic) {
      if (lower.contains(w)) return 'kn';
    }

    const hiPhonetic = [
      'sir dard',
      'sar dard',
      'dhundhla',
      'soojan',
      'sujan',
      'khoon',
      'halchal',
      'saans',
      'pet dard',
    ];
    for (final w in hiPhonetic) {
      if (lower.contains(w)) return 'hi';
    }

    return preferredLanguage ?? 'en';
  }

  static VoiceTriageResult parse({
    required String transcript,
    String? preferredLanguage,
    required String patientId,
    String? recordedByUserId,
  }) {
    final trimmed = transcript.trim();
    final lower = trimmed.toLowerCase();
    final lang = detectLanguage(trimmed, preferredLanguage: preferredLanguage);

    final bool hasHeadache = _matchesAny(trimmed, lower, const [
      'ತಲೆನೋವು',
      'ತಲೆ ನೋವು',
      'ತಲೆ ಸಿಡಿತ',
      'talanovu',
      'tale novu',
      'सिर दर्द',
      'सर दर्द',
      'सिरदर्द',
      'sir dard',
      'sar dard',
      'headache',
      'migraine',
    ]);

    final bool hasNeckPain = _matchesAny(trimmed, lower, const [
      'ಕುತ್ತಿಗೆ ನೋವು',
      'ಕುತ್ತಿಗೆ',
      'गर्दन',
      'neck pain',
      'base of neck',
    ]);

    final bool hasBlurredVision = _matchesAny(trimmed, lower, const [
      'ಮಸುಕು ದೃಷ್ಟಿ',
      'ಮಸುಕು',
      'ಕಣ್ಣು ಮಂಜು',
      'masuku',
      'धुंधला',
      'धुंधली',
      'dhundhla',
      'blur',
      'blurred vision',
      'blurry',
    ]);

    final bool hasPhotopsiaOrScotoma = _matchesAny(trimmed, lower, const [
      'ಮಿಂಚು',
      'ಕಪ್ಪು ಚುಕ್ಕೆ',
      'ಚುಕ್ಕೆ',
      'चमक',
      'काला धब्बा',
      'तारे दिख',
      'flashing',
      'spots',
      'dark spots',
      'scotoma',
      'photopsia',
    ]);

    final bool hasEdema = _matchesAny(trimmed, lower, const [
      'ಕಾಲು ಊತ',
      'ಮುಖ ಊತ',
      'ಊತ',
      'ಬಾವು',
      'kaalu oota',
      'oota',
      'सूजन',
      'पैर में सूजन',
      'soojan',
      'sujan',
      'swelling',
      'swollen',
      'edema',
      'puffy',
    ]);

    final bool hasSevereEdema = _matchesAny(trimmed, lower, const [
      'ತುಂಬಾ ಊತ',
      'ಮುಖ ಊತ',
      'बहुत सूजन',
      'चेहरे पर सूजन',
      'severe swelling',
      'face swelling',
    ]);

    final bool hasBleeding = _matchesAny(trimmed, lower, const [
      'ರಕ್ತಸ್ರಾವ',
      'ರಕ್ತ',
      'raktasrava',
      'rakta',
      'रक्तस्राव',
      'खून',
      'ब्लीडिंग',
      'khoon',
      'bleeding',
      'hemorrhage',
      'blood',
    ]);

    final bool hasReducedFetalMovement = _matchesAny(trimmed, lower, const [
      'ಮಗುವಿನ ಚಲನೆ ಕಡಿಮೆ',
      'ಚಲನೆ ಕಡಿಮೆ',
      'ಚಲನೆ ಇಲ್ಲ',
      'ಮಗು ಅಲ್ಲಾಡುತ್ತಿಲ್ಲ',
      'ಚಲನೆ',
      'हलचल कम',
      'हलचल नहीं',
      'बच्चा नहीं हिल',
      'halchal',
      'reduced fetal',
      'less movement',
      'not moving',
      'no kicks',
      'less kicks',
    ]);

    final bool hasBreathlessness = _matchesAny(trimmed, lower, const [
      'ಉಸಿರಾಟದ ತೊಂದರೆ',
      'ಉಸಿರುಗಟ್ಟುವಿಕೆ',
      'ಉಸಿರು',
      'usirata',
      'सांस फूल',
      'सांस लेने में तकलीफ',
      'दम घुट',
      'saans',
      'breathless',
      'shortness of breath',
      'difficulty breathing',
    ]);

    final bool hasAbdominalPain = _matchesAny(trimmed, lower, const [
      'ಹೊಟ್ಟೆ ನೋವು',
      'ಹೆರಿಗೆ ನೋವು',
      'hotte novu',
      'पेट दर्द',
      'प्रसव पीड़ा',
      'pet dard',
      'abdominal pain',
      'stomach pain',
      'contraction',
      'cramps',
    ]);

    final Map<String, dynamic> extracted = {};
    if (hasHeadache || hasNeckPain) {
      extracted['headache'] = hasNeckPain ? 'baseOfNeck' : 'forehead';
    }
    if (hasBlurredVision) extracted['blurred_vision'] = true;
    if (hasPhotopsiaOrScotoma) extracted['visual_aura_or_spots'] = true;
    if (hasEdema || hasSevereEdema) {
      extracted['pitting_edema'] = hasSevereEdema ? 'severe8mm' : 'moderate4mm';
    }
    if (hasBleeding) extracted['bleeding'] = true;
    if (hasReducedFetalMovement) extracted['reduced_fetal_movement'] = true;
    if (hasBreathlessness) extracted['breathlessness'] = true;
    if (hasAbdominalPain) extracted['abdominal_pain'] = true;

    // Derive triage severity & P0 SOS escalation
    final bool eclampsiaCluster =
        (hasHeadache || hasNeckPain) && (hasBlurredVision || hasPhotopsiaOrScotoma);
    final bool triggeredSos = hasBleeding ||
        eclampsiaCluster ||
        (hasReducedFetalMovement && hasAbdominalPain) ||
        (hasBreathlessness && (hasEdema || hasHeadache));

    final RiskSeverity urgency;
    if (triggeredSos) {
      urgency = RiskSeverity.critical;
    } else if (hasReducedFetalMovement ||
        hasBlurredVision ||
        hasPhotopsiaOrScotoma ||
        hasSevereEdema ||
        hasBreathlessness) {
      urgency = RiskSeverity.high;
    } else if (hasHeadache || hasEdema || hasAbdominalPain) {
      urgency = RiskSeverity.moderate;
    } else {
      urgency = RiskSeverity.low;
    }

    final int estSys = triggeredSos
        ? 158
        : urgency == RiskSeverity.high
            ? 142
            : urgency == RiskSeverity.moderate
                ? 128
                : 114;
    final int estDia = triggeredSos
        ? 102
        : urgency == RiskSeverity.high
            ? 92
            : urgency == RiskSeverity.moderate
                ? 82
                : 74;

    final now = DateTime.now().toUtc();
    final checkin = SubjectiveCheckin(
      id: 'vt_chk_${now.millisecondsSinceEpoch}',
      patientId: patientId,
      recordedByUserId: recordedByUserId,
      headacheLocation: hasNeckPain
          ? 'baseOfNeck'
          : (hasHeadache ? 'forehead' : 'none'),
      airHungerScore: hasBreathlessness ? 8 : (triggeredSos ? 6 : 2),
      hydrationColorHex: 0xFFFFFDD0,
      wrongnessScore: triggeredSos ? 9 : (urgency == RiskSeverity.high ? 7 : 3),
      nestingScore: 3,
      blurSeverity: hasBlurredVision ? 0.8 : 0.0,
      hasScotoma: hasPhotopsiaOrScotoma,
      scotomaCount: hasPhotopsiaOrScotoma ? 3 : 0,
      photopsiaIntensity: hasPhotopsiaOrScotoma ? 0.7 : 0.0,
      diplopiaPresent: false,
      onsetDurationMinutes: 30,
      estimatedSystolic: estSys,
      estimatedDiastolic: estDia,
      pittingEdemaDepth: hasSevereEdema
          ? 'severe8mm'
          : (hasEdema ? 'moderate4mm' : 'none'),
      severity: urgency,
      recordedAt: now,
    );

    return VoiceTriageResult(
      id: 'vt_${now.millisecondsSinceEpoch}',
      patientId: patientId,
      recordedByUserId: recordedByUserId,
      transcript: trimmed,
      detectedLanguage: lang,
      extractedSymptoms: extracted,
      urgencyLevel: urgency,
      autoFilledCheckin: checkin,
      triggeredSos: triggeredSos,
      recordedAt: now,
    );
  }

  static bool _matchesAny(
    String raw,
    String lower,
    List<String> keywords,
  ) {
    for (final k in keywords) {
      if (raw.contains(k) || lower.contains(k.toLowerCase())) {
        return true;
      }
    }
    return false;
  }
}
