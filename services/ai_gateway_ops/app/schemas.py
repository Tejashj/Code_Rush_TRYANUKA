from __future__ import annotations

from datetime import datetime, timezone
from typing import Literal, Optional

from pydantic import BaseModel, Field

CLINICAL_DISCLAIMER = (
    "Clinical Decision Support — Physician Verification Required. "
    "Not an autonomous medical diagnosis."
)


class SbarTriageRequest(BaseModel):
    patient_id: str
    patient_name: str = "Maternal Patient"
    gestational_weeks: Optional[int] = None
    systolic_bp: Optional[float] = None
    diastolic_bp: Optional[float] = None
    heart_rate_bpm: Optional[float] = None
    hb_gdl: Optional[float] = None
    fhr_bpm: Optional[float] = None
    compensatory_reserve_score: Optional[float] = None
    symptoms: list[str] = Field(default_factory=list)
    notes: str = ""


class SbarTriageSchema(BaseModel):
    patient_id: str
    priority_tier: Literal["P0", "P1", "P2"]
    situation: str
    background: str
    assessment: str
    recommendation: str
    red_flags_detected: list[str] = Field(default_factory=list)
    clinical_disclaimer: str = CLINICAL_DISCLAIMER
    model_used: str = "offline/chiguru-clinical-rules-v1"
    failover_chain: list[str] = Field(default_factory=list)


class VoiceTriageRequest(BaseModel):
    patient_id: str
    language_code: str = "kn"
    transcript: str
    systolic_bp: Optional[float] = None
    diastolic_bp: Optional[float] = None
    hb_gdl: Optional[float] = None
    fhr_bpm: Optional[float] = None
    compensatory_reserve_score: Optional[float] = None


class VoiceTriageSchema(BaseModel):
    patient_id: str
    language_code: str
    transcript: str
    english_summary: str
    detected_red_flags: list[str] = Field(default_factory=list)
    urgency_score: float = Field(ge=0.0, le=100.0)
    priority_tier: Literal["P0", "P1", "P2"]
    clinical_disclaimer: str = CLINICAL_DISCLAIMER
    model_used: str = "offline/chiguru-clinical-rules-v1"
    failover_chain: list[str] = Field(default_factory=list)


class MedicationItem(BaseModel):
    name: str
    dosage: str = "Unspecified"
    frequency: str = "Unspecified"
    trimester_safety_tier: Literal["safe", "caution", "contraindicated"] = "safe"
    warning: Optional[str] = None


class LabValues(BaseModel):
    hb_gdl: Optional[float] = None
    ogtt_2h_mg_dl: Optional[float] = None
    fasting_glucose_mg_dl: Optional[float] = None
    tsh_miu_l: Optional[float] = None
    urine_protein: Optional[str] = None


class PrescriptionAuditSchema(BaseModel):
    patient_id: Optional[str] = None
    trimester: int = Field(default=2, ge=1, le=3)
    medications: list[MedicationItem] = Field(default_factory=list)
    lab_values: LabValues = Field(default_factory=LabValues)
    overall_safety_status: Literal["safe", "review_required", "contraindicated_alert"] = "safe"
    safety_warnings: list[str] = Field(default_factory=list)
    clinical_disclaimer: str = CLINICAL_DISCLAIMER
    parser_backend: str = "structured_fallback"


class GuidelineMatch(BaseModel):
    id: str
    source: str
    title: str
    content: str
    trimester: str
    condition: str
    language: str
    score: float


class GuidelineQueryResponse(BaseModel):
    query: str
    filters: dict[str, Optional[str]]
    matches: list[GuidelineMatch]
    clinical_disclaimer: str = CLINICAL_DISCLAIMER


class GroundednessResult(BaseModel):
    passed: bool
    safety_score: float = Field(ge=0.0, le=1.0)
    violations: list[str] = Field(default_factory=list)
    red_flags_present: list[str] = Field(default_factory=list)


class TelemetryAuditRecord(BaseModel):
    trace_id: str
    operation: str
    model_used: str
    latency_ms: float
    groundedness: GroundednessResult
    timestamp: str = Field(
        default_factory=lambda: datetime.now(timezone.utc).isoformat()
    )
    metadata: dict[str, object] = Field(default_factory=dict)


class TelemetryAuditSummary(BaseModel):
    total_traces: int
    pass_rate: float
    recent_traces: list[TelemetryAuditRecord]
