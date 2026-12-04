"""Context-aware maternal specialist node implementations (kn, hi, en)."""

from __future__ import annotations

from app.agents.guardrails import (
    get_trimester,
    should_block_supine_or_inversion_yoga,
)


def handle_mental_health_epds(
    query: str,
    language: str,
    gestational_week: int,
    active_conditions: list[str],
) -> str:
    responses = {
        "kn": (
            f"ನೀವು ಗರ್ಭಾವಸ್ಥೆಯ {gestational_week}ನೇ ವಾರದಲ್ಲಿದ್ದೀರಿ. ನಿಮ್ಮ ಮನಸ್ಸಿನ ಒತ್ತಡ, ನಿದ್ರೆ ಮತ್ತು ಭಾವನೆಗಳನ್ನು "
            "ಹಂಚಿಕೊಂಡಿದ್ದಕ್ಕೆ ಧನ್ಯವಾದಗಳು. ಪ್ರತಿದಿನ 10 ನಿಮಿಷ ನಿಧಾನವಾಗಿ ಉಸಿರಾಟದ ಅಭ್ಯಾಸ ಮಾಡಿ, ಕುಟುಂಬದವರೊಂದಿಗೆ ಅಥವಾ "
            "ಆಶಾ ಕಾರ್ಯಕರ್ತರೊಂದಿಗೆ ಮಾತನಾಡಿ, ಮತ್ತು EPDS ತಪಾಸಣೆಗಾಗಿ ನಿಮ್ಮ PHC ವೈದ್ಯರನ್ನು ಭೇಟಿ ಮಾಡಿ."
        ),
        "hi": (
            f"आप गर्भावस्था के {gestational_week}वें सप्ताह में हैं। अपनी भावनाओं, नींद और तनाव को साझा करने के लिए धन्यवाद। "
            "प्रतिदिन 10 मिनट धीमी सांस लेने का अभ्यास करें, परिवार या आशा दीदी से बात करें, और EPDS जांच के लिए अपने PHC डॉक्टर से मिलें।"
        ),
        "en": (
            f"At week {gestational_week}, thank you for sharing how you are feeling. Perinatal mood and sleep changes "
            "are common and treatable. Try gentle 4-4-6 breathing, share how you feel with your ASHA worker or family, "
            "and schedule a supportive EPDS check-in with your PHC doctor."
        ),
    }
    return responses.get(language, responses["en"])


def handle_nutrition_chiguru(
    query: str,
    language: str,
    gestational_week: int,
    active_conditions: list[str],
) -> str:
    trimester = get_trimester(gestational_week)
    has_gdm = "gdm" in {c.strip().lower() for c in active_conditions} or "sugar" in query.lower() or "dipsi" in query.lower()

    if has_gdm:
        responses = {
            "kn": (
                f"ಟ್ರೈಮೆಸ್ಟರ್ {trimester} DIPSI ಗರ್ಭಾವಸ್ಥೆಯ ಮಧುಮೇಹ ಆಹಾರ ಸಲಹೆ: ಬಿಳಿ ಅನ್ನದ ಬದಲು ರಾಗಿ ಮುದ್ದೆ, "
                "ಹುರುಳಿ ಕಾಳು ಸಾರು, ನುಗ್ಗೆ ಸೊಪ್ಪು ಮತ್ತು ಹಸಿರು ತರಕಾರಿಗಳನ್ನು ಸಣ್ಣ ಪ್ರಮಾಣದಲ್ಲಿ ದಿನಕ್ಕೆ 5-6 ಬಾರಿ ಸೇವಿಸಿ. "
                "ಬೆಲ್ಲ ಮತ್ತು ಸಿಹಿ ಪಾನೀಯಗಳನ್ನು ತಪ್ಪಿಸಿ."
            ),
            "hi": (
                f"तिमाही {trimester} DIPSI गर्भकालीन मधुमेह आहार: सफेद चावल की जगह रागी मुड्डे, कुल्थी दाल (हॉर्स ग्राम), "
                "सहजन के पत्ते (मोरिंगा) और हरी पत्तेदार सब्जियां छोटे-छोटे भोजन में लें। गुड़ और मीठे पेय से बचें।"
            ),
            "en": (
                f"Trimester {trimester} DIPSI GDM Low-GI Chiguru Plan: Swap polished white rice for portioned ragi mudde, "
                "horse gram (huruli) saaru, moringa/drumstick leaves, and sautéed leafy greens across 5–6 small meals. "
                "Avoid jaggery/sweetened drinks and pair iron-rich greens with lemon."
            ),
        }
        return responses.get(language, responses["en"])

    responses = {
        "kn": (
            f"ಟ್ರೈಮೆಸ್ಟರ್ {trimester} ಮಲೆನಾಡು ಪೌಷ್ಟಿಕ ಆಹಾರ: ಕಬ್ಬಿಣಾಂಶ ಮತ್ತು ಕ್ಯಾಲ್ಸಿಯಂಗಾಗಿ ರಾಗಿ ಮುದ್ದೆ, ನುಗ್ಗೆ ಸೊಪ್ಪು, "
            "ಹುರುಳಿ ಕಾಳು, ಹಸಿರು ಸೊಪ್ಪುಗಳು ಮತ್ತು ಮಿತವಾಗಿ ಬೆಲ್ಲವನ್ನು ನಿಂಬೆ ರಸದೊಂದಿಗೆ ಸೇವಿಸಿ. ಪ್ರತಿದಿನ IFA ಮತ್ತು ಕ್ಯಾಲ್ಸಿಯಂ ಮಾತ್ರೆಗಳನ್ನು ತಪ್ಪದೆ ತೆಗೆದುಕೊಳ್ಳಿ."
        ),
        "hi": (
            f"तिमाही {trimester} मलनाड पोषण सलाह: आयरन, कैल्शियम और प्रोटीन के लिए रागी मुड्डे, सहजन के पत्ते, "
            "कुल्थी दाल, हरी पत्तेदार सब्जियां और सीमित मात्रा में गुड़ नींबू के साथ लें। रोज़ाना IFA और कैल्शियम की गोलियां समय पर लें।"
        ),
        "en": (
            f"Trimester {trimester} Chiguru Nutrition Plan: Include ragi mudde (calcium), moringa/drumstick leaves & leafy greens "
            "(iron/folate), horse gram (protein), and moderate jaggery with vitamin-C-rich lemon to boost iron absorption. "
            "Continue daily IFA and calcium tablets."
        ),
    }
    return responses.get(language, responses["en"])


def handle_prenatal_yoga(
    query: str,
    language: str,
    gestational_week: int,
    active_conditions: list[str],
) -> str:
    blocked, block_reason = should_block_supine_or_inversion_yoga(
        gestational_week=gestational_week,
        active_conditions=active_conditions,
    )
    if blocked:
        responses = {
            "kn": (
                f"ಸುರಕ್ಷತಾ ಫಿಲ್ಟರ್ ({block_reason}): ಅಂಗಾತ ಮಲಗುವ (supine) ಮತ್ತು ತಲೆಕೆಳಗಾದ (inversion) ಯೋಗಾಸನಗಳನ್ನು ನಿರ್ಬಂಧಿಸಲಾಗಿದೆ. "
                "ಬದಲಾಗಿ ಕುಳಿತು ಮಾಡುವ ಅನುಲೋಮ-ವಿಲೋಮ ಪ್ರಾಣಾಯಾಮ, ಬಟರ್‌ಫ್ಲೈ (ಬದ್ಧಕೋಣಾಸನ) ಮತ್ತು ಎಡಭಾಗಕ್ಕೆ ತಿರುಗಿ ವಿಶ್ರಾಂತಿ ಪಡೆಯಿರಿ."
            ),
            "hi": (
                f"सुरक्षा फ़िल्टर ({block_reason}): पीठ के बल लेटने वाले (supine) और उल्टे (inversion) योगासन वर्जित हैं। "
                "इसके बजाय बैठकर अनुलोम-विलोम प्राणायाम, तितली आसन (बद्धकोणासन) और बाईं करवट आराम करें।"
            ),
            "en": (
                f"Safety Filter Active ({block_reason}): Supine and inversion poses are blocked. "
                "Practice seated Anulom-Vilom pranayama, gentle seated butterfly (Baddha Konasana), "
                "cat-cow (if comfortable), and left-lateral rest."
            ),
        }
        return responses.get(language, responses["en"])

    trimester = get_trimester(gestational_week)
    responses = {
        "kn": (
            f"ಟ್ರೈಮೆಸ್ಟರ್ {trimester} ಸುರಕ್ಷಿತ ಪ್ರಸವಪೂರ್ವ ಯೋಗ: ಕುಳಿತು ಮಾಡುವ ಉಸಿರಾಟದ ಅಭ್ಯಾಸ (ಪ್ರಾಣಾಯಾಮ), "
            "ಮಾರ್ಜಾಲಾಸನ (Cat-Cow) ಮತ್ತು ಮೃದುವಾದ ನಡಿಗೆ ಅಭ್ಯಾಸ ಮಾಡಿ. ನೋವು ಅಥವಾ ತಲೆತಿರುಗುವಿಕೆ ಅನಿಸಿದರೆ ತಕ್ಷಣ ನಿಲ್ಲಿಸಿ."
        ),
        "hi": (
            f"तिमाही {trimester} सुरक्षित प्रसवपूर्व योग: बैठकर प्राणायाम, हल्का मार्जरासन (Cat-Cow) और धीमी सैर करें। "
            "किसी भी दर्द या चक्कर आने पर तुरंत रुक जाएं।"
        ),
        "en": (
            f"Trimester {trimester} Safe Prenatal Yoga: Practice seated deep breathing (pranayama), "
            "gentle Cat-Cow stretches, and short walks. Stop immediately if you feel pain or dizziness."
        ),
    }
    return responses.get(language, responses["en"])


def handle_medication_explainer(
    query: str,
    language: str,
    gestational_week: int,
    active_conditions: list[str],
) -> str:
    trimester = get_trimester(gestational_week)
    responses = {
        "kn": (
            f"ಟ್ರೈಮೆಸ್ಟರ್ {trimester} ಔಷಧಿ ಮತ್ತು ಲ್ಯಾಬ್ ವರದಿ ಮಾಹಿತಿ: ಗರ್ಭಾವಸ್ಥೆಯಲ್ಲಿ ಯಾವುದೇ ನೋವು ನಿವಾರಕ (NSAID) ಅಥವಾ "
            "ರಕ್ತದೊತ್ತಡದ ಮಾತ್ರೆಗಳನ್ನು ವೈದ್ಯರ ಸಲಹೆಯಿಲ್ಲದೆ ತೆಗೆದುಕೊಳ್ಳಬೇಡಿ. ನಿಮ್ಮ ಲ್ಯಾಬ್ ವರದಿ ಅಥವಾ ಪ್ರಿಸ್ಕ್ರಿಪ್ಷನ್ ಅನ್ನು "
            "OCR ಸ್ಕ್ಯಾನ್ ಮೂಲಕ ಅಪ್‌ಲೋಡ್ ಮಾಡಿ."
        ),
        "hi": (
            f"तिमाही {trimester} दवा और लैब रिपोर्ट जानकारी: गर्भावस्था में बिना डॉक्टर की सलाह के कोई भी दर्द निवारक (NSAID) "
            "या रक्तचाप की दवा न लें। सटीक जांच के लिए अपनी रिपोर्ट OCR स्कैन द्वारा साझा करें।"
        ),
        "en": (
            f"Trimester {trimester} Medication & Lab Explainer: Avoid self-medicating with NSAIDs (especially in Trimester 3), "
            "ACE inhibitors, or valproate during pregnancy. Share your prescription or lab report via the OCR guardrail "
            "check so your PHC doctor can verify trimester safety."
        ),
    }
    return responses.get(language, responses["en"])


def handle_lactation_postpartum(
    query: str,
    language: str,
    gestational_week: int,
    active_conditions: list[str],
) -> str:
    responses = {
        "kn": (
            "ಸ್ತನ್ಯಪಾನ ಮತ್ತು ಪ್ರಸವೋತ್ತರ ಆರೈಕೆ: ಮಗುವಿನ ಬಾಯಿಯು ಸಂಪೂರ್ಣವಾಗಿ ಸ್ತನದ ಕಪ್ಪು ಭಾಗವನ್ನು (areola) ಹಿಡಿಯುವಂತೆ "
            "ಚಿನ್-ಟು-ಬ್ರೆಸ್ಟ್ ಸ್ಥಿತಿಯಲ್ಲಿ ಹಾಲುಣಿಸಿ. ಪ್ರಸವದ ನಂತರದ ರಕ್ತಸ್ರಾವ (lochia) ಮತ್ತು ಗಾಯವನ್ನು ಸ್ವಚ್ಛವಾಗಿಡಿ; ದುರ್ವಾಸನೆ ಅಥವಾ "
            "ಜ್ವರ ಕಂಡುಬಂದರೆ ತಕ್ಷಣ PHC ಗೆ ಭೇಟಿ ನೀಡಿ."
        ),
        "hi": (
            "स्तनपान और प्रसवोत्तर देखभाल: शिशु को अच्छी लैचिंग के लिए ठोड़ी से स्तन (chin-to-breast) स्थिति में दूध पिलाएं। "
            "प्रसवोत्तर स्राव (लोचिया) और टांकों को साफ-सुथरा रखें; दुर्गंध या बुखार होने पर तुरंत PHC जाएं।"
        ),
        "en": (
            "Lactation & Postpartum Recovery: Ensure a deep asymmetric latch (baby's chin touching breast, wide open mouth) "
            "and feed on demand 8–12 times daily. Keep perineal/C-section wounds clean and dry; monitor lochia for foul odor "
            "or heavy clots and report any fever to your PHC."
        ),
    }
    return responses.get(language, responses["en"])


def handle_welfare_schemes(
    query: str,
    language: str,
    gestational_week: int,
    active_conditions: list[str],
) -> str:
    responses = {
        "kn": (
            "ಕರ್ನಾಟಕ ಮಾತೃ ಕಲ್ಯಾಣ ಯೋಜನೆಗಳು:\n"
            "1. ತಾಯಿ ಕಾರ್ಡ್ (Thayi Card): ಹತ್ತಿರದ PHC/ಆಶಾ ಮೂಲಕ ನೋಂದಣಿ.\n"
            "2. ಪ್ರಧಾನ ಮಂತ್ರಿ ಮಾತೃ ವಂದನಾ ಯೋಜನೆ (PMMVY): ₹5,000 (ಮೊದಲ ಮಗು) / ₹6,000 (ಎರಡನೇ ಹೆಣ್ಣು ಮಗು) ನೆರವು.\n"
            "3. ಜನನಿ ಸುರಕ್ಷಾ ಯೋಜನೆ (JSY): ಸರ್ಕಾರಿ ಆಸ್ಪತ್ರೆ ಹೆರಿಗೆಗೆ ನಗದು ಪ್ರೋತ್ಸಾಹ.\n"
            "4. 108 ನಗು-ಮಗು: ಉಚಿತ ಆಂಬ್ಯುಲೆನ್ಸ್ ಮತ್ತು ಮನೆಗೆ ಮರಳುವ ಸೇವೆ.\n"
            "ಅಗತ್ಯ ದಾಖಲೆಗಳು: ಆಧಾರ್, ತಾಯಿ ಕಾರ್ಡ್, ಆಧಾರ್ ಲಿಂಕ್ ಬ್ಯಾಂಕ್ ಪಾಸ್‌ಬುಕ್, RCH ID."
        ),
        "hi": (
            "कर्नाटक मातृ कल्याण योजनाएं:\n"
            "1. थाई कार्ड (Thayi Card): नजदीकी PHC/आशा के माध्यम से पंजीकरण।\n"
            "2. PMMVY: ₹5,000 / ₹6,000 मातृत्व लाभ।\n"
            "3. जननी सुरक्षा योजना (JSY): संस्थागत प्रसव सहायता।\n"
            "4. 108 नगु-मगु: मुफ्त प्रसव और घर वापसी एम्बुलेंस।\n"
            "आवश्यक दस्तावेज: आधार कार्ड, थाई कार्ड, आधार-लिंक्ड बैंक पासबुक, RCH ID।"
        ),
        "en": (
            "Karnataka Maternal Welfare Schemes Checklist:\n"
            "- Thayi Card: Register at nearest PHC / with ASHA worker (mandatory RCH tracking).\n"
            "- PMMVY (Mathru Vandana): Conditional cash maternity benefit (requires Aadhaar, Thayi Card, Aadhaar-seeded bank account).\n"
            "- JSY (Janani Suraksha Yojana): Institutional delivery cash incentive at PHC/FRU/District Hospital.\n"
            "- 108 Nagu-Magu: Free ambulance transport to facility and drop-back home post-delivery.\n"
            "Checklist: Aadhaar, Thayi Card, RCH ID, Bank Passbook, MCP/ANC records."
        ),
    }
    return responses.get(language, responses["en"])


SPECIALIST_HANDLERS = {
    "mental_health_epds": handle_mental_health_epds,
    "nutrition_chiguru": handle_nutrition_chiguru,
    "prenatal_yoga": handle_prenatal_yoga,
    "medication_explainer": handle_medication_explainer,
    "lactation_postpartum": handle_lactation_postpartum,
    "welfare_schemes": handle_welfare_schemes,
}
