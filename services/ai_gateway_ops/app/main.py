from __future__ import annotations

from typing import Optional

from fastapi import FastAPI, File, Form, Query, UploadFile
from pydantic import BaseModel

from .document_parser import ClinicalDocumentParser
from .gateway import ModelGateway
from .rag_store import HybridGuidelineStore
from .schemas import (
    GuidelineQueryResponse,
    PrescriptionAuditSchema,
    SbarTriageRequest,
    SbarTriageSchema,
    TelemetryAuditSummary,
    VoiceTriageRequest,
    VoiceTriageSchema,
)
from .telemetry import ClinicalTelemetryOps

app = FastAPI(
    title="Chiguru AI Gateway & LLMOps Service",
    version="1.0.0",
    description="Unified LiteLLM Gateway, Qdrant Hybrid RAG, Docling OCR Parser, and OpenTelemetry/Langfuse Clinical Guardrails.",
)

gateway = ModelGateway()
rag_store = HybridGuidelineStore()
doc_parser = ClinicalDocumentParser()
telemetry_ops = ClinicalTelemetryOps()


class HealthResponse(BaseModel):
    status: str
    service: str
    stacks: list[str]


@app.get("/health", response_model=HealthResponse)
def health() -> HealthResponse:
    return HealthResponse(
        status="ok",
        service="chiguru-ai-gateway-ops",
        stacks=[
            "litellm-gateway",
            "qdrant-hybrid-rag",
            "docling-clinical-ocr",
            "otel-langfuse-guardrails",
        ],
    )


@app.post("/api/v1/gateway/sbar", response_model=SbarTriageSchema)
async def gateway_sbar(request: SbarTriageRequest) -> SbarTriageSchema:
    with telemetry_ops.trace_span("gateway.sbar") as (trace_id, start):
        result = await gateway.generate_sbar(request)
        groundedness = telemetry_ops.evaluate_clinical_safety(
            response_text=f"{result.assessment} {result.recommendation} {result.clinical_disclaimer}",
            priority_tier=result.priority_tier,
            systolic_bp=request.systolic_bp,
            diastolic_bp=request.diastolic_bp,
            hb_gdl=request.hb_gdl,
            fhr_bpm=request.fhr_bpm,
            compensatory_reserve_score=request.compensatory_reserve_score,
        )
        telemetry_ops.record_audit(
            trace_id=trace_id,
            operation="gateway.sbar",
            model_used=result.model_used,
            start_time=start,
            groundedness=groundedness,
            metadata={"patient_id": request.patient_id, "priority_tier": result.priority_tier},
        )
        return result


@app.post("/api/v1/gateway/voice-triage", response_model=VoiceTriageSchema)
async def gateway_voice_triage(request: VoiceTriageRequest) -> VoiceTriageSchema:
    with telemetry_ops.trace_span("gateway.voice_triage") as (trace_id, start):
        result = await gateway.analyze_voice_triage(request)
        groundedness = telemetry_ops.evaluate_clinical_safety(
            response_text=f"{result.english_summary} {result.clinical_disclaimer}",
            priority_tier=result.priority_tier,
            systolic_bp=request.systolic_bp,
            diastolic_bp=request.diastolic_bp,
            hb_gdl=request.hb_gdl,
            fhr_bpm=request.fhr_bpm,
            compensatory_reserve_score=request.compensatory_reserve_score,
        )
        telemetry_ops.record_audit(
            trace_id=trace_id,
            operation="gateway.voice_triage",
            model_used=result.model_used,
            start_time=start,
            groundedness=groundedness,
            metadata={
                "patient_id": request.patient_id,
                "language_code": request.language_code,
                "priority_tier": result.priority_tier,
            },
        )
        return result


@app.get("/api/v1/rag/guidelines", response_model=GuidelineQueryResponse)
def query_guidelines(
    query: str = Query(..., min_length=2),
    trimester: Optional[str] = Query(default=None),
    condition: Optional[str] = Query(default=None),
    language: Optional[str] = Query(default=None),
    limit: int = Query(default=4, ge=1, le=10),
) -> GuidelineQueryResponse:
    with telemetry_ops.trace_span("rag.guidelines") as (trace_id, start):
        res = rag_store.search(
            query=query,
            trimester=trimester,
            condition=condition,
            language=language,
            limit=limit,
        )
        groundedness = telemetry_ops.evaluate_clinical_safety(
            response_text=res.clinical_disclaimer,
        )
        telemetry_ops.record_audit(
            trace_id=trace_id,
            operation="rag.guidelines",
            model_used="qdrant-hybrid-rag",
            start_time=start,
            groundedness=groundedness,
            metadata={"query": query, "match_count": len(res.matches)},
        )
        return res


@app.post("/api/v1/ocr/parse-clinical-doc", response_model=PrescriptionAuditSchema)
async def parse_clinical_doc(
    file: Optional[UploadFile] = File(default=None),
    raw_text: Optional[str] = Form(default=None),
    patient_id: Optional[str] = Form(default=None),
    trimester: int = Form(default=2),
) -> PrescriptionAuditSchema:
    with telemetry_ops.trace_span("ocr.parse_clinical_doc") as (trace_id, start):
        file_bytes = await file.read() if file is not None else None
        filename = file.filename if (file is not None and file.filename) else "clinical_doc.txt"
        audit = doc_parser.parse(
            raw_text=raw_text,
            file_bytes=file_bytes,
            filename=filename,
            patient_id=patient_id,
            trimester=trimester,
        )
        groundedness = telemetry_ops.evaluate_clinical_safety(
            response_text=f"{'; '.join(audit.safety_warnings)} {audit.clinical_disclaimer}",
            priority_tier="P0"
            if (audit.lab_values.hb_gdl is not None and audit.lab_values.hb_gdl < 7.0)
            else None,
            hb_gdl=audit.lab_values.hb_gdl,
        )
        telemetry_ops.record_audit(
            trace_id=trace_id,
            operation="ocr.parse_clinical_doc",
            model_used=audit.parser_backend,
            start_time=start,
            groundedness=groundedness,
            metadata={
                "patient_id": patient_id,
                "trimester": trimester,
                "medications": len(audit.medications),
            },
        )
        return audit


@app.get("/api/v1/telemetry/audit", response_model=TelemetryAuditSummary)
def get_telemetry_audit(limit: int = Query(default=25, ge=1, le=100)) -> TelemetryAuditSummary:
    return telemetry_ops.get_audit_summary(limit=limit)
