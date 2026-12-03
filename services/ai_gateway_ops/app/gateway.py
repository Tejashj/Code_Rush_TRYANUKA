from __future__ import annotations

import asyncio
import json
import re
from typing import Any, Awaitable, Callable, Optional, Type, TypeVar

import litellm
from pydantic import BaseModel

from .config import Settings, get_settings
from .schemas import (
    CLINICAL_DISCLAIMER,
    SbarTriageRequest,
    SbarTriageSchema,
    VoiceTriageRequest,
    VoiceTriageSchema,
)

TModel = TypeVar("TModel", bound=BaseModel)
CompletionCallable = Callable[..., Awaitable[Any]]

_KANNADA_TULU_RED_FLAGS: dict[str, str] = {
    "ತಲೆನೋವು": "Severe headache (preeclampsia screen)",
    "ಮಸುಕು": "Blurred vision",
    "ರಕ್ತಸ್ರಾವ": "Vaginal bleeding / PPH risk",
    "ರಕ್ತ": "Bleeding reported",
    "ಸೆಳೆತ": "Convulsions / eclampsia risk",
    "ಚಲನೆ ಕಡಿಮೆ": "Reduced fetal movements",
    "ಉಸಿರಾಟ": "Breathlessness",
    "ದಾಹ": "Excessive thirst / GDM check",
    "bleeding": "Vaginal bleeding / PPH risk",
    "headache": "Severe headache",
    "vision": "Blurred vision",
    "seizure": "Convulsions / eclampsia risk",
    "convulsion": "Convulsions / eclampsia risk",
    "reduced movement": "Reduced fetal movements",
    "chest pain": "Epigastric / chest pain",
}


def detect_vital_red_flags(
    *,
    systolic_bp: Optional[float] = None,
    diastolic_bp: Optional[float] = None,
    hb_gdl: Optional[float] = None,
    fhr_bpm: Optional[float] = None,
    compensatory_reserve_score: Optional[float] = None,
) -> list[str]:
    flags: list[str] = []
    if (systolic_bp is not None and systolic_bp >= 140) or (
        diastolic_bp is not None and diastolic_bp >= 90
    ):
        flags.append(
            f"Hypertensive crisis / Preeclampsia threshold (BP {systolic_bp or '--'}/{diastolic_bp or '--'} mmHg)"
        )
    if hb_gdl is not None and hb_gdl < 7.0:
        flags.append(f"Severe Anemia (Hb {hb_gdl:.1f} g/dL < 7.0 g/dL)")
    if compensatory_reserve_score is not None and compensatory_reserve_score < 35.0:
        flags.append(
            f"PPH Compensatory Reserve Critical ({compensatory_reserve_score:.0f} < 35)"
        )
    if fhr_bpm is not None and fhr_bpm < 110.0:
        flags.append(f"Fetal Bradycardia / Distress (FHR {fhr_bpm:.0f} bpm < 110)")
    return flags


def _extract_json_payload(raw_text: str) -> str:
    cleaned = raw_text.strip()
    fence_match = re.search(r"```(?:json)?\s*(\{.*?\})\s*```", cleaned, flags=re.DOTALL)
    if fence_match:
        return fence_match.group(1)
    brace_match = re.search(r"\{.*\}", cleaned, flags=re.DOTALL)
    if brace_match:
        return brace_match.group(0)
    return cleaned


class ModelGateway:
    """Stack #3: Unified LiteLLM multi-provider router with timeout failover."""

    def __init__(
        self,
        settings: Optional[Settings] = None,
        completion_fn: Optional[CompletionCallable] = None,
    ) -> None:
        self.settings = settings or get_settings()
        self._completion_fn = completion_fn or litellm.acompletion

    def build_model_chain(self, *, is_audio: bool = False) -> list[dict[str, Any]]:
        chain: list[dict[str, Any]] = []
        if self.settings.groq_api_key:
            chain.append(
                {
                    "model": "groq/whisper-large-v3" if is_audio else "groq/llama-3.3-70b-versatile",
                    "api_key": self.settings.groq_api_key,
                }
            )
        if self.settings.gemini_api_key:
            chain.append(
                {
                    "model": "gemini/gemini-2.5-flash",
                    "api_key": self.settings.gemini_api_key,
                }
            )
        if self.settings.ollama_base_url:
            chain.append(
                {
                    "model": "ollama/llama3.2",
                    "api_base": self.settings.ollama_base_url,
                }
            )
        return chain

    async def _invoke_with_failover(
        self,
        *,
        prompt: str,
        schema_cls: Type[TModel],
        fallback_builder: Callable[[list[str]], TModel],
        is_audio: bool = False,
    ) -> TModel:
        attempted_chain: list[str] = []
        providers = self.build_model_chain(is_audio=is_audio)

        for provider in providers:
            model_name = str(provider["model"])
            attempted_chain.append(model_name)
            try:
                kwargs: dict[str, Any] = {
                    "model": model_name,
                    "messages": [
                        {
                            "role": "system",
                            "content": (
                                "You are a maternal clinical decision support assistant. "
                                "Return ONLY valid JSON matching the requested schema. "
                                f"Always include clinical_disclaimer='{CLINICAL_DISCLAIMER}'."
                            ),
                        },
                        {"role": "user", "content": prompt},
                    ],
                    "temperature": 0.1,
                    "response_format": {"type": "json_object"},
                }
                if "api_key" in provider:
                    kwargs["api_key"] = provider["api_key"]
                if "api_base" in provider:
                    kwargs["api_base"] = provider["api_base"]

                response = await asyncio.wait_for(
                    self._completion_fn(**kwargs),
                    timeout=self.settings.gateway_timeout_sec,
                )
                content = response.choices[0].message.content
                if isinstance(content, dict):
                    content = json.dumps(content)
                parsed = schema_cls.model_validate_json(_extract_json_payload(str(content)))
                data = parsed.model_dump()
                data["model_used"] = model_name
                data["failover_chain"] = attempted_chain
                data["clinical_disclaimer"] = CLINICAL_DISCLAIMER
                return schema_cls.model_validate(data)
            except Exception as exc:  # noqa: BLE001
                attempted_chain[-1] = f"{model_name}:failed({type(exc).__name__})"

        attempted_chain.append("offline/chiguru-clinical-rules-v1")
        return fallback_builder(attempted_chain)

    async def generate_sbar(self, req: SbarTriageRequest) -> SbarTriageSchema:
        vital_flags = detect_vital_red_flags(
            systolic_bp=req.systolic_bp,
            diastolic_bp=req.diastolic_bp,
            hb_gdl=req.hb_gdl,
            fhr_bpm=req.fhr_bpm,
            compensatory_reserve_score=req.compensatory_reserve_score,
        )
        all_flags = [*vital_flags, *req.symptoms]

        def _offline_fallback(chain: list[str]) -> SbarTriageSchema:
            tier = "P0" if vital_flags else ("P1" if req.symptoms else "P2")
            return SbarTriageSchema(
                patient_id=req.patient_id,
                priority_tier=tier,
                situation=(
                    f"{req.patient_name} (W{req.gestational_weeks or '--'}) "
                    f"presenting with {len(all_flags)} flagged clinical signal(s)."
                ),
                background=(
                    f"Vitals: BP {req.systolic_bp or '--'}/{req.diastolic_bp or '--'} mmHg, "
                    f"HR {req.heart_rate_bpm or '--'} bpm, Hb {req.hb_gdl or '--'} g/dL, "
                    f"FHR {req.fhr_bpm or '--'} bpm. {req.notes}".strip()
                ),
                assessment=(
                    f"Detected red flags: {'; '.join(all_flags)}."
                    if all_flags
                    else "Stable baseline telemetry; routine ANC monitoring."
                ),
                recommendation=(
                    "Immediate P0 PHC Medical Officer review, stabilization, and 108 referral readiness."
                    if tier == "P0"
                    else "Schedule ASHA follow-up and PHC obstetric review."
                ),
                red_flags_detected=all_flags,
                clinical_disclaimer=CLINICAL_DISCLAIMER,
                model_used="offline/chiguru-clinical-rules-v1",
                failover_chain=chain,
            )

        prompt = (
            f"Generate strict JSON for SbarTriageSchema for request: {req.model_dump_json()}. "
            f"Mandatory red flags already detected: {all_flags}."
        )
        result = await self._invoke_with_failover(
            prompt=prompt,
            schema_cls=SbarTriageSchema,
            fallback_builder=_offline_fallback,
        )
        # Deterministic safety guardrail: vital red flags always force P0.
        if vital_flags and result.priority_tier != "P0":
            result = result.model_copy(
                update={
                    "priority_tier": "P0",
                    "red_flags_detected": list(
                        dict.fromkeys([*vital_flags, *result.red_flags_detected])
                    ),
                }
            )
        return result

    async def analyze_voice_triage(self, req: VoiceTriageRequest) -> VoiceTriageSchema:
        lower = req.transcript.lower()
        transcript_flags = [
            label
            for keyword, label in _KANNADA_TULU_RED_FLAGS.items()
            if keyword.lower() in lower
        ]
        vital_flags = detect_vital_red_flags(
            systolic_bp=req.systolic_bp,
            diastolic_bp=req.diastolic_bp,
            hb_gdl=req.hb_gdl,
            fhr_bpm=req.fhr_bpm,
            compensatory_reserve_score=req.compensatory_reserve_score,
        )
        combined_flags = list(dict.fromkeys([*vital_flags, *transcript_flags]))

        def _offline_fallback(chain: list[str]) -> VoiceTriageSchema:
            if vital_flags or any(
                "bleeding" in f.lower() or "eclampsia" in f.lower()
                for f in transcript_flags
            ):
                tier = "P0"
                urgency = 92.0
            elif combined_flags:
                tier = "P1"
                urgency = 68.0
            else:
                tier = "P2"
                urgency = 24.0

            summary = (
                f"[{req.language_code.upper()} Voice Triage] "
                + (
                    f"Red flags identified: {', '.join(combined_flags)}."
                    if combined_flags
                    else "Routine maternal symptom check-in; no acute red flags."
                )
            )
            return VoiceTriageSchema(
                patient_id=req.patient_id,
                language_code=req.language_code,
                transcript=req.transcript,
                english_summary=summary,
                detected_red_flags=combined_flags,
                urgency_score=urgency,
                priority_tier=tier,
                clinical_disclaimer=CLINICAL_DISCLAIMER,
                model_used="offline/chiguru-clinical-rules-v1",
                failover_chain=chain,
            )

        prompt = (
            f"Analyze maternal voice transcript into VoiceTriageSchema JSON: {req.model_dump_json()}. "
            f"Detected flags: {combined_flags}."
        )
        result = await self._invoke_with_failover(
            prompt=prompt,
            schema_cls=VoiceTriageSchema,
            fallback_builder=_offline_fallback,
        )
        if vital_flags and result.priority_tier != "P0":
            result = result.model_copy(
                update={
                    "priority_tier": "P0",
                    "urgency_score": max(result.urgency_score, 90.0),
                    "detected_red_flags": list(
                        dict.fromkeys([*vital_flags, *result.detected_red_flags])
                    ),
                }
            )
        return result
