"""Pydantic contracts aligned with packages/chiguru_shared Dart models."""

from datetime import datetime, timezone
from typing import Literal, Optional
from pydantic import BaseModel, Field

ConsultationType = Literal["in_person_phc", "teleconsult", "urgent_referral"]
AppointmentStatus = Literal["requested", "confirmed", "completed", "cancelled"]
CollectionMode = Literal["phc_lab", "asha_home_sample"]
LabStatus = Literal["booked", "sample_collected", "processing", "result_ready"]
VaccineCode = Literal["TT_1", "TT_2", "TT_BOOSTER", "TDAP", "INFLUENZA"]
ImmunizationStatus = Literal["upcoming", "due_now", "administered", "overdue"]
AgentPersona = Literal[
    "mental_health_epds",
    "nutrition_chiguru",
    "prenatal_yoga",
    "medication_explainer",
    "lactation_postpartum",
    "welfare_schemes",
]
SupportedLanguage = Literal["kn", "hi", "en"]
StockStatus = Literal["adequate", "low", "stockout"]


# --- Appointments ---
class CareAppointmentCreate(BaseModel):
    patient_id: str
    doctor_id: Optional[str] = None
    facility_name: str
    scheduled_at: datetime
    consultation_type: ConsultationType = "in_person_phc"
    attached_vitals_summary: Optional[str] = None
    doctor_notes: Optional[str] = None


class CareAppointmentStatusUpdate(BaseModel):
    status: AppointmentStatus
    doctor_notes: Optional[str] = None


class CareAppointmentOut(BaseModel):
    id: str
    patient_id: str
    doctor_id: Optional[str] = None
    facility_name: str
    scheduled_at: datetime
    consultation_type: ConsultationType
    status: AppointmentStatus
    attached_vitals_summary: Optional[str] = None
    doctor_notes: Optional[str] = None


# --- Lab Bookings ---
class LabTestBookingCreate(BaseModel):
    patient_id: str
    ordered_by_doctor_id: Optional[str] = None
    test_panel_name: str
    collection_mode: CollectionMode = "phc_lab"
    scheduled_date: datetime


class LabTestResultUpdate(BaseModel):
    status: LabStatus = "result_ready"
    result_summary: str
    hb_g_dl: Optional[float] = None
    ogtt_2h_mg_dl: Optional[float] = None
    urine_proteinuria: Optional[bool] = None
    abnormal_flag: Optional[bool] = None


class LabTestBookingOut(BaseModel):
    id: str
    patient_id: str
    ordered_by_doctor_id: Optional[str] = None
    test_panel_name: str
    collection_mode: CollectionMode
    scheduled_date: datetime
    status: LabStatus
    result_summary: Optional[str] = None
    abnormal_flag: bool = False


# --- Immunizations ---
class MaternalImmunizationOut(BaseModel):
    id: str
    patient_id: str
    vaccine_code: VaccineCode
    due_gestational_week: int
    status: ImmunizationStatus
    administered_date: Optional[datetime] = None
    administered_by_facility: Optional[str] = None
    batch_number: Optional[str] = None
    sms_reminder_drafted: Optional[str] = None


class AdministerImmunizationRequest(BaseModel):
    administered_by_facility: str
    batch_number: str
    language: SupportedLanguage = "kn"
    administered_date: Optional[datetime] = None


# --- Multi-Agent Concierge ---
class SpecialistChatRequest(BaseModel):
    patient_id: str
    session_id: str
    user_query: str
    language: SupportedLanguage = "en"
    agent_persona: Optional[AgentPersona] = None
    gestational_week: int = Field(default=20, ge=1, le=44)
    active_conditions: list[str] = Field(default_factory=list)
    district: str = "shivamogga"
    assigned_doctor_id: Optional[str] = None


class SpecialistAgentMessageOut(BaseModel):
    id: str
    patient_id: str
    session_id: str
    agent_persona: AgentPersona
    language: SupportedLanguage
    user_query: str
    agent_response: str
    safety_guardrail_triggered: bool = False
    escalated_to_doctor: bool = False
    created_at: datetime = Field(default_factory=lambda: datetime.now(timezone.utc))


# --- Prescription & Lab OCR Guardrail Parser ---
class OcrAnalyzeRequest(BaseModel):
    patient_id: str
    ocr_text: str
    gestational_week: int = Field(ge=1, le=44)
    active_conditions: list[str] = Field(default_factory=list)


class DrugSafetyFinding(BaseModel):
    medication: str
    severity: Literal["contraindicated", "caution", "safe"]
    reason: str


class OcrAnalyzeResponse(BaseModel):
    patient_id: str
    gestational_week: int
    trimester: int
    contraindications_found: list[DrugSafetyFinding]
    handoff_summary_4lines: list[str]
    requires_doctor_review: bool


# --- Regional Chiguru PHC Stockout & Risk Heatmap ---
class PhcInventoryUpdate(BaseModel):
    facility_id: str
    facility_name: str
    taluk: str
    latitude: float
    longitude: float
    active_high_risk_count: int = Field(ge=0)
    iron_folate_stock_status: StockStatus = "adequate"
    oxytocin_stock_status: StockStatus = "adequate"
    mgso4_stock_status: StockStatus = "adequate"
    blood_units_available: int = Field(ge=0)


class PhcStockoutHeatmapEntryOut(BaseModel):
    facility_id: str
    facility_name: str
    taluk: str
    latitude: float
    longitude: float
    active_high_risk_count: int
    iron_folate_stock_status: StockStatus
    oxytocin_stock_status: StockStatus
    mgso4_stock_status: StockStatus
    blood_units_available: int
    composite_stress_score: float = Field(ge=0.0, le=100.0)
    updated_at: datetime = Field(default_factory=lambda: datetime.now(timezone.utc))
