"""Unit and integration tests for Chiguru Care Orchestrator."""

from datetime import date, timedelta
from fastapi.testclient import TestClient

from app.clients import store
from app.main import app
from app.routers.immunizations import compute_gestational_week
from app.routers.operations import compute_composite_stress_score

client = TestClient(app)


def test_health_endpoint():
    resp = client.get("/health")
    assert resp.status_code == 200
    assert resp.json()["status"] == "ok"


def test_red_flag_guardrail_escalation_english_and_kannada():
    # English red-flag: severe headache + blurred vision
    en_resp = client.post(
        "/api/v1/agents/chat",
        json={
            "patient_id": "pat_en_1",
            "session_id": "sess_1",
            "user_query": "I have severe headache and blurred vision since morning",
            "language": "en",
            "gestational_week": 32,
            "district": "shivamogga",
            "assigned_doctor_id": "doc_1",
        },
    )
    assert en_resp.status_code == 200
    en_data = en_resp.json()
    assert en_data["safety_guardrail_triggered"] is True
    assert en_data["escalated_to_doctor"] is True
    assert "URGENT CLINICAL ALERT (P0)" in en_data["agent_response"]
    assert "Decision-Support Notice" in en_data["agent_response"]

    # Kannada red-flag: vaginal bleeding (ರಕ್ತಸ್ರಾವ)
    kn_resp = client.post(
        "/api/v1/agents/chat",
        json={
            "patient_id": "pat_kn_1",
            "session_id": "sess_2",
            "user_query": "ನನಗೆ ರಕ್ತಸ್ರಾವ ಆಗುತ್ತಿದೆ",
            "language": "kn",
            "gestational_week": 24,
            "district": "shivamogga",
            "assigned_doctor_id": "doc_2",
        },
    )
    assert kn_resp.status_code == 200
    kn_data = kn_resp.json()
    assert kn_data["safety_guardrail_triggered"] is True
    assert kn_data["escalated_to_doctor"] is True
    assert "ತುರ್ತು ವೈದ್ಯಕೀಯ ಎಚ್ಚರಿಕೆ (P0)" in kn_data["agent_response"]
    assert "ರೋಗನಿರ್ಣಯವಲ್ಲ" in kn_data["agent_response"]

    # Verify urgent alerts written to medmesh_alerts and Firebase RTDB /live_alerts
    assert len(store.medmesh_alerts) == 2
    assert "/live_alerts/shivamogga/pat_en_1" in store.firebase_live_alerts
    assert "/live_alerts/shivamogga/pat_kn_1" in store.firebase_live_alerts


def test_trimester_aware_prenatal_yoga_contraindication_filtering():
    # Trimester 3 must block supine/inversion poses
    t3_resp = client.post(
        "/api/v1/agents/chat",
        json={
            "patient_id": "pat_yoga_t3",
            "session_id": "sess_y1",
            "user_query": "Suggest prenatal yoga poses for me",
            "language": "en",
            "agent_persona": "prenatal_yoga",
            "gestational_week": 30,
            "active_conditions": [],
        },
    )
    assert t3_resp.status_code == 200
    t3_data = t3_resp.json()
    assert t3_data["safety_guardrail_triggered"] is False
    assert "Supine and inversion poses are blocked" in t3_data["agent_response"]

    # Trimester 2 with preeclampsia must also block supine/inversion poses
    pe_resp = client.post(
        "/api/v1/agents/chat",
        json={
            "patient_id": "pat_yoga_pe",
            "session_id": "sess_y2",
            "user_query": "Can I do stretching yoga?",
            "language": "en",
            "agent_persona": "prenatal_yoga",
            "gestational_week": 20,
            "active_conditions": ["preeclampsia"],
        },
    )
    assert pe_resp.status_code == 200
    assert "Supine and inversion poses are blocked" in pe_resp.json()["agent_response"]

    # Trimester 2 without risk flags allows normal prenatal yoga
    t2_resp = client.post(
        "/api/v1/agents/chat",
        json={
            "patient_id": "pat_yoga_t2",
            "session_id": "sess_y3",
            "user_query": "Suggest safe yoga",
            "language": "en",
            "agent_persona": "prenatal_yoga",
            "gestational_week": 20,
            "active_conditions": [],
        },
    )
    assert t2_resp.status_code == 200
    assert "Safe Prenatal Yoga" in t2_resp.json()["agent_response"]


def test_nutrition_chiguru_and_welfare_schemes_specialists():
    nutri_resp = client.post(
        "/api/v1/agents/chat",
        json={
            "patient_id": "pat_nutri",
            "session_id": "sess_n1",
            "user_query": "What should I eat for gestational diabetes?",
            "language": "en",
            "agent_persona": "nutrition_chiguru",
            "gestational_week": 26,
            "active_conditions": ["gdm"],
        },
    )
    assert nutri_resp.status_code == 200
    assert "ragi mudde" in nutri_resp.json()["agent_response"].lower()

    welfare_resp = client.post(
        "/api/v1/agents/chat",
        json={
            "patient_id": "pat_w1",
            "session_id": "sess_w1",
            "user_query": "Tell me about Thayi card and PMMVY",
            "language": "kn",
            "agent_persona": "welfare_schemes",
            "gestational_week": 16,
        },
    )
    assert welfare_resp.status_code == 200
    assert "ತಾಯಿ ಕಾರ್ಡ್" in welfare_resp.json()["agent_response"]


def test_bookings_and_abnormal_lab_auto_flagging():
    appt_resp = client.post(
        "/api/v1/bookings/appointments",
        json={
            "patient_id": "pat_b1",
            "doctor_id": "doc_1",
            "facility_name": "Thirthahalli PHC",
            "scheduled_at": "2026-12-10T10:00:00Z",
            "consultation_type": "teleconsult",
        },
    )
    assert appt_resp.status_code == 200
    appt_id = appt_resp.json()["id"]

    patch_appt = client.patch(
        f"/api/v1/bookings/appointments/{appt_id}/status",
        json={"status": "confirmed", "doctor_notes": "Bring ANC card"},
    )
    assert patch_appt.status_code == 200
    assert patch_appt.json()["status"] == "confirmed"

    lab_resp = client.post(
        "/api/v1/bookings/labs",
        json={
            "patient_id": "pat_b1",
            "ordered_by_doctor_id": "doc_1",
            "test_panel_name": "CBC + Hb & 75g OGTT DIPSI",
            "collection_mode": "asha_home_sample",
            "scheduled_date": "2026-12-11T09:00:00Z",
        },
    )
    assert lab_resp.status_code == 200
    lab_id = lab_resp.json()["id"]

    result_resp = client.patch(
        f"/api/v1/bookings/labs/{lab_id}/result",
        json={
            "status": "result_ready",
            "result_summary": "Hb 9.8 g/dL, 2h OGTT 152 mg/dL",
            "hb_g_dl": 9.8,
            "ogtt_2h_mg_dl": 152.0,
        },
    )
    assert result_resp.status_code == 200
    assert result_resp.json()["abnormal_flag"] is True
    assert len(store.doctor_notifications) == 1
    assert len(store.medmesh_alerts) == 1


def test_immunization_schedule_and_sms_reminder_drafting():
    lmp = date.today() - timedelta(weeks=16)
    assert compute_gestational_week(lmp_date=lmp) == 16

    sched_resp = client.get(f"/api/v1/immunizations/pat_imm_1?lmp_date={lmp.isoformat()}")
    assert sched_resp.status_code == 200
    records = sched_resp.json()
    codes = [r["vaccine_code"] for r in records]
    assert codes == ["TT_1", "TT_2", "INFLUENZA", "TDAP"]
    tt1 = records[0]
    assert tt1["status"] == "due_now"

    admin_resp = client.post(
        f"/api/v1/immunizations/{tt1['id']}/administer",
        json={
            "administered_by_facility": "Thirthahalli PHC",
            "batch_number": "KA-TT-2026-11",
            "language": "kn",
        },
    )
    assert admin_resp.status_code == 200
    admin_data = admin_resp.json()
    assert admin_data["status"] == "administered"
    assert "TT_1" in admin_data["sms_reminder_drafted"]
    assert "TT_2" in admin_data["sms_reminder_drafted"]


def test_drug_trimester_safety_checker_and_ocr_handoff():
    # Teratogenic ACE inhibitor + T3 NSAID
    ocr_resp = client.post(
        "/api/v1/records/analyze-ocr",
        json={
            "patient_id": "pat_ocr_1",
            "ocr_text": "Tab Enalapril 5mg OD; Tab Ibuprofen 400mg SOS",
            "gestational_week": 32,
            "active_conditions": ["preeclampsia"],
        },
    )
    assert ocr_resp.status_code == 200
    data = ocr_resp.json()
    assert data["trimester"] == 3
    assert data["requires_doctor_review"] is True
    meds = {f["medication"]: f["severity"] for f in data["contraindications_found"]}
    assert meds["enalapril"] == "contraindicated"
    assert meds["ibuprofen"] == "contraindicated"
    assert len(data["handoff_summary_4lines"]) == 4


def test_phc_stockout_stress_scoring_and_heatmap_endpoint():
    low_stress = compute_composite_stress_score(
        active_high_risk_count=1,
        iron_folate_stock_status="adequate",
        oxytocin_stock_status="adequate",
        mgso4_stock_status="adequate",
        blood_units_available=10,
    )
    high_stress = compute_composite_stress_score(
        active_high_risk_count=9,
        iron_folate_stock_status="stockout",
        oxytocin_stock_status="stockout",
        mgso4_stock_status="stockout",
        blood_units_available=0,
    )
    assert 0.0 <= low_stress < high_stress <= 100.0

    heatmap_resp = client.get("/api/v1/operations/phc-heatmap")
    assert heatmap_resp.status_code == 200
    facilities = heatmap_resp.json()
    names = {f["facility_name"] for f in facilities}
    assert {
        "Thirthahalli PHC",
        "Sagara FRU-CHC",
        "Hosanagara PHC",
        "Sringeri PHC",
        "McGann District Hospital",
    }.issubset(names)
    # Sorted descending by composite_stress_score
    scores = [f["composite_stress_score"] for f in facilities]
    assert scores == sorted(scores, reverse=True)
