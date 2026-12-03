from __future__ import annotations

import asyncio
from pathlib import Path
from types import SimpleNamespace

import pytest
from fastapi.testclient import TestClient

from app.config import Settings
from app.document_parser import ClinicalDocumentParser
from app.gateway import ModelGateway
from app.main import app
from app.rag_store import HybridGuidelineStore
from app.schemas import SbarTriageRequest, VoiceTriageRequest
from app.telemetry import ClinicalTelemetryOps


@pytest.mark.asyncio
async def test_gateway_timeout_failover_and_red_flag_p0_enforcement() -> None:
    call_log: list[str] = []

    async def mock_completion(**kwargs):
        model = kwargs["model"]
        call_log.append(model)
        if model.startswith("groq/"):
            await asyncio.sleep(0.25)  # Exceeds 0.05s timeout -> triggers failover
        if model.startswith("gemini/"):
            # Return valid JSON even if LLM mistakenly tries P2; gateway must enforce P0.
            payload = (
                '{"patient_id":"pat-1","priority_tier":"P2",'
                '"situation":"Elevated BP","background":"W34",'
                '"assessment":"Needs review","recommendation":"Observe",'
                '"red_flags_detected":[]}'
            )
            return SimpleNamespace(
                choices=[SimpleNamespace(message=SimpleNamespace(content=payload))]
            )
        raise RuntimeError("Unexpected model")

    settings = Settings(
        groq_api_key="test-groq",
        gemini_api_key="test-gemini",
        gateway_timeout_sec=0.05,
    )
    gw = ModelGateway(settings=settings, completion_fn=mock_completion)
    result = await gw.generate_sbar(
        SbarTriageRequest(
            patient_id="pat-1",
            patient_name="Lakshmi",
            gestational_weeks=34,
            systolic_bp=152,
            diastolic_bp=98,
        )
    )

    assert call_log == ["groq/llama-3.3-70b-versatile", "gemini/gemini-2.5-flash"]
    assert result.model_used == "gemini/gemini-2.5-flash"
    assert result.priority_tier == "P0"
    assert "Physician Verification Required" in result.clinical_disclaimer
    assert any("152" in flag for flag in result.red_flags_detected)


@pytest.mark.asyncio
async def test_gateway_offline_fallback_voice_triage_kannada() -> None:
    gw = ModelGateway(settings=Settings())
    res = await gw.analyze_voice_triage(
        VoiceTriageRequest(
            patient_id="pat-kn-1",
            language_code="kn",
            transcript="ತೀವ್ರ ತಲೆನೋವು ಮತ್ತು ರಕ್ತಸ್ರಾವ ಕಾಣಿಸುತ್ತಿದೆ",
            hb_gdl=6.4,
        )
    )
    assert res.model_used == "offline/chiguru-clinical-rules-v1"
    assert res.priority_tier == "P0"
    assert res.urgency_score >= 90.0
    assert any("Severe Anemia" in flag for flag in res.detected_red_flags)


def test_qdrant_hybrid_rag_guideline_retrieval_with_metadata_filters() -> None:
    store = HybridGuidelineStore(settings=Settings())

    anemia_res = store.search(
        query="IV iron sucrose threshold hemoglobin",
        trimester="2",
        condition="anemia",
        language="en",
    )
    assert len(anemia_res.matches) >= 1
    assert anemia_res.matches[0].id == "nhm-anemia-iron-sucrose"

    kannada_welfare = store.search(
        query="Thayi Card PMMVY",
        language="kn",
    )
    assert len(kannada_welfare.matches) >= 1
    assert kannada_welfare.matches[0].language == "kn"


def test_document_parser_trimester_safety_and_labs() -> None:
    parser = ClinicalDocumentParser()
    sample_rx = """
    Patient ANC Rx (Trimester 3):
    Tab Labetalol 100mg BD
    Tab Ibuprofen 400mg TDS
    Cap Enalapril 5mg OD
    Lab Results:
    Hb: 6.8 g/dL
    2h OGTT: 156 mg/dL
    TSH: 3.4 mIU/L
    Urine Protein: ++
    """
    audit = parser.parse(raw_text=sample_rx, patient_id="pat-rx-1", trimester=3)

    assert audit.overall_safety_status == "contraindicated_alert"
    med_by_name = {m.name: m for m in audit.medications}
    assert med_by_name["Labetalol"].trimester_safety_tier == "safe"
    assert med_by_name["Ibuprofen"].trimester_safety_tier == "caution"
    assert med_by_name["Enalapril"].trimester_safety_tier == "contraindicated"
    assert audit.lab_values.hb_gdl == pytest.approx(6.8)
    assert audit.lab_values.ogtt_2h_mg_dl == pytest.approx(156.0)
    assert audit.lab_values.tsh_miu_l == pytest.approx(3.4)
    assert audit.lab_values.urine_protein == "++"


def test_telemetry_clinical_guardrail_evaluator(tmp_path: Path) -> None:
    trace_file = tmp_path / "traces.jsonl"
    ops = ClinicalTelemetryOps(settings=Settings(trace_log_path=trace_file))

    bad = ops.evaluate_clinical_safety(
        response_text="Patient has preeclampsia.",
        priority_tier="P2",
        systolic_bp=150,
        diastolic_bp=96,
        fhr_bpm=104,
    )
    assert bad.passed is False
    assert len(bad.violations) == 2

    good = ops.evaluate_clinical_safety(
        response_text="Escalate immediately. Clinical Decision Support — Physician Verification Required.",
        priority_tier="P0",
        compensatory_reserve_score=28.0,
    )
    assert good.passed is True
    assert good.safety_score == 1.0


def test_fastapi_endpoints_end_to_end() -> None:
    client = TestClient(app)

    health_res = client.get("/health")
    assert health_res.status_code == 200
    assert health_res.json()["status"] == "ok"

    sbar_res = client.post(
        "/api/v1/gateway/sbar",
        json={
            "patient_id": "pat-e2e",
            "patient_name": "Kavya",
            "gestational_weeks": 35,
            "systolic_bp": 148,
            "diastolic_bp": 94,
        },
    )
    assert sbar_res.status_code == 200
    assert sbar_res.json()["priority_tier"] == "P0"

    rag_res = client.get(
        "/api/v1/rag/guidelines",
        params={"query": "DIPSI 75g OGTT", "condition": "gdm"},
    )
    assert rag_res.status_code == 200
    assert rag_res.json()["matches"][0]["id"] == "dipsi-gdm-criteria"

    ocr_res = client.post(
        "/api/v1/ocr/parse-clinical-doc",
        data={
            "raw_text": "Tab Misoprostol 200mcg OD\nHb: 8.5 g/dL",
            "patient_id": "pat-e2e",
            "trimester": "2",
        },
    )
    assert ocr_res.status_code == 200
    assert ocr_res.json()["overall_safety_status"] == "contraindicated_alert"

    audit_res = client.get("/api/v1/telemetry/audit")
    assert audit_res.status_code == 200
    assert audit_res.json()["total_traces"] >= 1
