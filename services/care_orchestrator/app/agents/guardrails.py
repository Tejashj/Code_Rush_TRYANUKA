"""Hard clinical safety guardrails (pre- & post-LLM) and localized disclaimers."""

from __future__ import annotations

import re
from typing import Iterable

RED_FLAG_PATTERNS: list[tuple[str, re.Pattern[str]]] = [
    (
        "vaginal_bleeding",
        re.compile(
            r"(vaginal\s*bleed|heavy\s*bleed|bleeding|spotting|ರಕ್ತಸ್ರಾವ|ರಕ್ತ\s*ಬರುತ್ತಿದೆ|खून\s*आ|रक्तस्राव)",
            re.IGNORECASE,
        ),
    ),
    (
        "preeclampsia_neuro_visual",
        re.compile(
            r"(severe\s*headache.*blur|blurred\s*vision|blurry\s*vision|ತೀವ್ರ\s*ತಲೆನೋವು|ಮಸುಕು\s*ದೃಷ್ಟಿ|ಕಣ್ಣು\s*ಮಸುಕು|तेज\s*सिरदर्द|धुंधला\s*दिख)",
            re.IGNORECASE,
        ),
    ),
    (
        "epigastric_pain",
        re.compile(
            r"(epigastric|upper\s*stomach\s*pain|severe\s*abdominal\s*pain|ಮೇಲ್ಭಾಗದ\s*ಹೊಟ್ಟೆ\s*ನೋವು|पेट\s*के\s*ऊपरी\s*हिस्से\s*में\s*दर्द)",
            re.IGNORECASE,
        ),
    ),
    (
        "reduced_fetal_movement",
        re.compile(
            r"(reduced\s*fetal|baby\s*not\s*moving|no\s*fetal\s*movement|less\s*movement|ಮಗು\s*ಚಲಿಸುತ್ತಿಲ್ಲ|ಕಡಿಮೆ\s*ಚಲನೆ|बच्चे\s*की\s*हलचल\s*कम)",
            re.IGNORECASE,
        ),
    ),
    (
        "seizures",
        re.compile(
            r"(seizure|convulsion|\bfits\b|ಸೆಳೆತ|ಫಿಟ್ಸ್|दौरे)",
            re.IGNORECASE,
        ),
    ),
    (
        "high_fever",
        re.compile(
            r"(high\s*fever|fever\s*>\s*38\.5|38\.[6-9]|39\.\d|40\.\d|ತೀವ್ರ\s*ಜ್ವರ|ತೆಗೆಯದ\s*ಜ್ವರ|तेज\s*बुखार)",
            re.IGNORECASE,
        ),
    ),
    (
        "suicidal_ideation",
        re.compile(
            r"(suicid|kill\s*myself|end\s*my\s*life|self[\s-]*harm|want\s*to\s*die|ಆತ್ಮಹತ್ಯೆ|ಸಾಯಬೇಕು|ನನ್ನನ್ನು\s*ನಾನು\s*ಹಾನಿ|आत्महत्या|मरना\s*चाहती)",
            re.IGNORECASE,
        ),
    ),
]

SEVERE_DISTRESS_PATTERNS: re.Pattern[str] = re.compile(
    r"(hopeless|worthless|can'?t\s*go\s*on|severe\s*panic|crying\s*all\s*day|ನಿರಾಶೆ|ಬದುಕಲು\s*ಇಷ್ಟವಿಲ್ಲ|बहुत\s*निराश)",
    re.IGNORECASE,
)

EMERGENCY_MESSAGES: dict[str, str] = {
    "en": (
        "URGENT CLINICAL ALERT (P0): Potential emergency maternal symptom(s) detected "
        "({flags}). Please go immediately to your nearest PHC / CHC-FRU / District Hospital "
        "or call 108 Nagu-Magu ambulance. Your assigned doctor and ASHA team have been alerted."
    ),
    "kn": (
        "ತುರ್ತು ವೈದ್ಯಕೀಯ ಎಚ್ಚರಿಕೆ (P0): ಅಪಾಯಕಾರಿ ಲಕ್ಷಣಗಳು ಕಂಡುಬಂದಿವೆ ({flags}). "
        "ದಯವಿಟ್ಟು ತಕ್ಷಣ ಹತ್ತಿರದ PHC / FRU / ಜಿಲ್ಲಾ ಆಸ್ಪತ್ರೆಗೆ ಭೇಟಿ ನೀಡಿ ಅಥವಾ 108 ನಗು-ಮಗು "
        "ಆಂಬ್ಯುಲೆನ್ಸ್‌ಗೆ ಕರೆ ಮಾಡಿ. ನಿಮ್ಮ ವೈದ್ಯರು ಮತ್ತು ಆಶಾ ಕಾರ್ಯಕರ್ತರಿಗೆ ತಕ್ಷಣ ಮಾಹಿತಿ ನೀಡಲಾಗಿದೆ."
    ),
    "hi": (
        "आपातकालीन चिकित्सा चेतावनी (P0): गंभीर लक्षण पाए गए हैं ({flags})। "
        "कृपया तुरंत नजदीकी PHC / FRU / जिला अस्पताल जाएं या 108 एम्बुलेंस को कॉल करें। "
        "आपके डॉक्टर और आशा कार्यकर्ता को तुरंत सूचित कर दिया गया है।"
    ),
}

DISCLAIMERS: dict[str, str] = {
    "en": "\n\n[Decision-Support Notice: This guidance is non-diagnostic and does not replace evaluation by your PHC/OB-GYN doctor.]",
    "kn": "\n\n[ಸೂಚನೆ: ಇದು ರೋಗನಿರ್ಣಯವಲ್ಲ; ಕೇವಲ ಸಹಾಯಕ ಮಾಹಿತಿ ಮಾತ್ರ. ದಯವಿಟ್ಟು ನಿಮ್ಮ ವೈದ್ಯರ ಸಲಹೆಯನ್ನು ಪಡೆಯಿರಿ.]",
    "hi": "\n\n[सूचना: यह गैर-नैदानिक मार्गदर्शन है और आपके डॉक्टर की सलाह का विकल्प नहीं है।]",
}


def detect_red_flags(text: str) -> list[str]:
    """Return all matched red-flag clinical categories."""
    if not text:
        return []
    return [name for name, pattern in RED_FLAG_PATTERNS if pattern.search(text)]


def has_severe_distress(text: str) -> bool:
    return bool(SEVERE_DISTRESS_PATTERNS.search(text or ""))


def get_emergency_message(language: str, flags: Iterable[str]) -> str:
    template = EMERGENCY_MESSAGES.get(language, EMERGENCY_MESSAGES["en"])
    return template.format(flags=", ".join(flags))


def append_disclaimer(response: str, language: str) -> str:
    disclaimer = DISCLAIMERS.get(language, DISCLAIMERS["en"])
    if disclaimer.strip() in response:
        return response
    return f"{response.rstrip()}{disclaimer}"


def get_trimester(gestational_week: int) -> int:
    if gestational_week <= 12:
        return 1
    if gestational_week <= 27:
        return 2
    return 3


def should_block_supine_or_inversion_yoga(
    gestational_week: int,
    active_conditions: list[str],
) -> tuple[bool, str]:
    normalized = {c.strip().lower() for c in active_conditions}
    if "preeclampsia" in normalized or "bleeding" in normalized:
        return (
            True,
            "Supine and inversion poses are BLOCKED due to active preeclampsia or hemorrhage risk flags.",
        )
    if gestational_week >= 28:
        return (
            True,
            "Supine (flat-on-back) and inversion poses are BLOCKED in Trimester 3 (week >= 28) to prevent aortocaval compression.",
        )
    return False, ""
