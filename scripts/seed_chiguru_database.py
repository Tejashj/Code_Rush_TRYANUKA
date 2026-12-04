#!/usr/bin/env python3
"""
Standalone, idempotent cloud database seeder for Chiguru Maternal Health Platform.
Upserts the Chiguru maternal cohort, ASHA worker Kavitha, 7-day rolling vitals,
Digital Twin forecasts, 3D fetal womb timelines, anemia, Doppler NST, PPH shock,
metabolic glycemic logs, facility readiness, ambulance dispatches, ASHA visits,
and HR anomaly alerts directly into Supabase PostgreSQL and Firebase RTDB.
"""

from __future__ import annotations

import argparse
import json
import os
import urllib.error
import urllib.request
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import Any


def load_env_files() -> None:
    root = Path(__file__).resolve().parent.parent
    candidates = [
        root / ".env",
        root / "doctor-desktop-app" / ".env",
        root / "maternal-app-patient" / ".env",
    ]
    for env_path in candidates:
        if not env_path.exists():
            continue
        for raw_line in env_path.read_text(encoding="utf-8").splitlines():
            line = raw_line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            key, val = line.split("=", 1)
            key = key.strip()
            val = val.strip().strip('"').strip("'")
            if key and key not in os.environ and val:
                os.environ[key] = val


def build_seed_payloads(now: datetime) -> dict[str, tuple[str, list[dict[str, Any]]]]:
    def iso(dt: datetime) -> str:
        return dt.astimezone(timezone.utc).isoformat()

    profiles = [
        {
            "id": "asha_kavitha_thirthahalli",
            "full_name": "Kavitha (Thirthahalli PHC)",
            "role": "asha_worker",
            "phone_number": "+919448011001",
            "district": "Thirthahalli PHC",
            "village": "Megaravalli",
            "phc_center": "Thirthahalli PHC",
            "created_at": iso(now - timedelta(days=180)),
        },
        {
            "id": "doc-ananya",
            "full_name": "Dr. Ananya Rao (OBG)",
            "role": "doctor",
            "phone_number": "+919448011002",
            "district": "Shivamogga",
            "phc_center": "Thirthahalli PHC",
            "created_at": iso(now - timedelta(days=365)),
        },
        {
            "id": "pat-lakshmi",
            "full_name": "Lakshmi Devadiga",
            "role": "patient",
            "phone_number": "+919900112202",
            "district": "Sagara CHC",
            "village": "Anandapura",
            "phc_center": "Sagara CHC",
            "gestational_week": 31,
            "asha_worker_id": "asha_kavitha_thirthahalli",
            "doctor_id": "doc-ananya",
            "created_at": iso(now - timedelta(days=60)),
        },
        {
            "id": "pat-meena",
            "full_name": "Meena Kumari",
            "role": "patient",
            "phone_number": "+919900112203",
            "district": "Thirthahalli PHC",
            "village": "Agumbe",
            "phc_center": "Thirthahalli PHC",
            "gestational_week": 28,
            "asha_worker_id": "asha_kavitha_thirthahalli",
            "doctor_id": "doc-ananya",
            "created_at": iso(now - timedelta(days=45)),
        },
        {
            "id": "pat-anitha",
            "full_name": "Anitha Gowda",
            "role": "patient",
            "phone_number": "+919900112204",
            "district": "Hosanagara PHC",
            "village": "Ripponpet",
            "phc_center": "Hosanagara PHC",
            "gestational_week": 40,
            "asha_worker_id": "asha_kavitha_thirthahalli",
            "doctor_id": "doc-ananya",
            "created_at": iso(now - timedelta(days=90)),
        },
        {
            "id": "pat-deepa",
            "full_name": "Deepa Kulal",
            "role": "patient",
            "phone_number": "+919900112205",
            "district": "Sringeri PHC",
            "village": "Kigga",
            "phc_center": "Sringeri PHC",
            "gestational_week": 37,
            "asha_worker_id": "asha_kavitha_thirthahalli",
            "doctor_id": "doc-ananya",
            "created_at": iso(now - timedelta(days=75)),
        },
        {
            "id": "pat-kavya",
            "full_name": "Kavya Naik",
            "role": "patient",
            "phone_number": "+919900112206",
            "district": "Thirthahalli PHC",
            "village": "Koppa",
            "phc_center": "Thirthahalli PHC",
            "gestational_week": 34,
            "asha_worker_id": "asha_kavitha_thirthahalli",
            "doctor_id": "doc-ananya",
            "created_at": iso(now - timedelta(days=50)),
        },
    ]

    vitals_logs: list[dict[str, Any]] = []
    lak_sbp = [110, 110, 111, 110, 112, 126, 146]
    lak_dbp = [70, 70, 71, 70, 72, 82, 94]
    for i in range(7):
        vitals_logs.append(
            {
                "id": f"seed-vit-lak-{i}",
                "patient_id": "pat-lakshmi",
                "recorded_by_user_id": "asha_kavitha_thirthahalli",
                "systolic_bp": lak_sbp[i],
                "diastolic_bp": lak_dbp[i],
                "heart_rate": 102 if i == 6 else 80,
                "spo2": 95.5 if i == 6 else 98.5,
                "temperature": 36.9,
                "body_weight": 59.0 + i * 0.2,
                "blood_glucose": 94.0,
                "risk_score": 88.0 if i == 6 else 24.0,
                "severity": "critical" if i == 6 else "low",
                "source": "seed_chiguru_database",
                "recorded_at": iso(now - timedelta(days=6 - i)),
            }
        )

    for pid, sbp, dbp, hr, risk, sev in [
        ("pat-meena", 108, 68, 106, 82.0, "critical"),
        ("pat-anitha", 92, 60, 124, 91.0, "critical"),
        ("pat-deepa", 124, 80, 86, 58.0, "moderate"),
        ("pat-kavya", 114, 74, 78, 18.0, "low"),
    ]:
        for i in range(7):
            vitals_logs.append(
                {
                    "id": f"seed-vit-{pid}-{i}",
                    "patient_id": pid,
                    "recorded_by_user_id": "asha_kavitha_thirthahalli",
                    "systolic_bp": sbp if i == 6 else 112,
                    "diastolic_bp": dbp if i == 6 else 72,
                    "heart_rate": hr if i == 6 else 80,
                    "spo2": 97.5,
                    "temperature": 36.8,
                    "body_weight": 58.0,
                    "blood_glucose": 134.0 if pid == "pat-deepa" else 90.0,
                    "risk_score": risk if i == 6 else 20.0,
                    "severity": sev if i == 6 else "low",
                    "source": "seed_chiguru_database",
                    "recorded_at": iso(now - timedelta(days=6 - i)),
                }
            )

    digital_twin_forecasts = [
        {
            "id": "seed-dt-lakshmi",
            "patient_id": "pat-lakshmi",
            "recorded_by_user_id": "asha_kavitha_thirthahalli",
            "computed_at": iso(now),
            "preeclampsia_risk_72h": 86.4,
            "preterm_risk_72h": 62.0,
            "personal_bp_baseline_systolic": 110.6,
            "personal_bp_baseline_diastolic": 70.6,
            "bp_drift_delta": 35.4,
            "active_modality_count": 5,
            "total_modality_count": 6,
            "contributing_factors": [
                "BP drift +35 mmHg vs personal 7-day baseline (111/71)",
                "Asymmetric IUGR (<10th percentile)",
            ],
            "trajectory_points": [
                {"hours_ahead": 0, "preeclampsia_risk": 72.0, "preterm_risk": 52.0},
                {"hours_ahead": 24, "preeclampsia_risk": 78.5, "preterm_risk": 56.0},
                {"hours_ahead": 48, "preeclampsia_risk": 83.0, "preterm_risk": 59.5},
                {"hours_ahead": 72, "preeclampsia_risk": 86.4, "preterm_risk": 62.0},
            ],
        }
    ]

    fetal_womb_twin_snapshots = [
        {
            "id": "seed-fwt-lak-12",
            "patient_id": "pat-lakshmi",
            "recorded_at": iso(now - timedelta(weeks=19)),
            "gestational_weeks": 12,
            "estimated_fetal_weight_grams": 58.0,
            "growth_percentile": 48.0,
            "biparietal_diameter_mm": 21.0,
            "head_circumference_mm": 78.0,
            "abdominal_circumference_mm": 62.0,
            "femur_length_mm": 9.0,
            "fetal_heart_rate_bpm": 156.0,
            "placental_perfusion_score": 0.90,
            "amniotic_fluid_index_cm": 11.5,
            "fetal_presentation": "breech",
            "uterine_tone_state": "relaxed",
            "movement_activity_level": 0.80,
            "clinical_stage_notes": "Baseline first-trimester dating scan normal.",
            "is_projected_forecast": False,
        },
        {
            "id": "seed-fwt-lak-31",
            "patient_id": "pat-lakshmi",
            "recorded_at": iso(now),
            "gestational_weeks": 31,
            "estimated_fetal_weight_grams": 1320.0,
            "growth_percentile": 9.5,
            "biparietal_diameter_mm": 77.0,
            "head_circumference_mm": 288.0,
            "abdominal_circumference_mm": 244.0,
            "femur_length_mm": 58.0,
            "fetal_heart_rate_bpm": 134.0,
            "placental_perfusion_score": 0.52,
            "amniotic_fluid_index_cm": 7.4,
            "fetal_presentation": "cephalic",
            "uterine_tone_state": "braxton_hicks",
            "movement_activity_level": 0.56,
            "clinical_stage_notes": "Asymmetric IUGR (<10th pct) with placental-insufficiency drift.",
            "is_projected_forecast": False,
        },
        {
            "id": "seed-fwt-deepa-37",
            "patient_id": "pat-deepa",
            "recorded_at": iso(now),
            "gestational_weeks": 37,
            "estimated_fetal_weight_grams": 3680.0,
            "growth_percentile": 93.5,
            "biparietal_diameter_mm": 92.0,
            "head_circumference_mm": 332.0,
            "abdominal_circumference_mm": 352.0,
            "femur_length_mm": 72.0,
            "fetal_heart_rate_bpm": 140.0,
            "placental_perfusion_score": 0.84,
            "amniotic_fluid_index_cm": 19.2,
            "fetal_presentation": "cephalic",
            "uterine_tone_state": "braxton_hicks",
            "movement_activity_level": 0.82,
            "clinical_stage_notes": "Macrosomia-watch DIPSI GDM trajectory (>90th pct).",
            "is_projected_forecast": False,
        },
    ]

    anemia_screenings = [
        {
            "id": "seed-anemia-meena",
            "patient_id": "pat-meena",
            "recorded_by_user_id": "asha_kavitha_thirthahalli",
            "scanned_at": iso(now),
            "capture_site": "conjunctiva",
            "estimated_hb_gdl": 6.3,
            "anemia_tier": "severe",
            "confidence_score": 0.92,
            "white_balance_calibrated": True,
            "needs_iron_sucrose_referral": True,
        }
    ]

    doppler_nst_strips = [
        {
            "id": "seed-nst-lakshmi",
            "patient_id": "pat-lakshmi",
            "recorded_by_user_id": "asha_kavitha_thirthahalli",
            "recorded_at": iso(now),
            "baseline_fhr_bpm": 134.0,
            "short_term_variability_ms": 4.2,
            "accelerations_count": 1,
            "decelerations_count": 2,
            "nst_classification": "non_reactive",
            "fhr_trace_bpm": [136, 134, 132, 118, 112, 128, 134, 135],
            "is_simulated_source": False,
        }
    ]

    pph_shock_assessments = [
        {
            "id": "seed-pph-anitha",
            "patient_id": "pat-anitha",
            "recorded_by_user_id": "asha_kavitha_thirthahalli",
            "assessed_at": iso(now),
            "heart_rate_bpm": 124.0,
            "systolic_bp": 92.0,
            "shock_index": 1.35,
            "ppg_perfusion_index": 0.48,
            "dicrotic_notch_present": False,
            "compensatory_reserve_score": 26.0,
            "risk_tier": "critical_pph",
            "estimated_minutes_to_decompensation": 16,
        }
    ]

    metabolic_glycemic_logs = [
        {
            "id": "seed-gdm-deepa",
            "patient_id": "pat-deepa",
            "recorded_by_user_id": "asha_kavitha_thirthahalli",
            "recorded_at": iso(now),
            "fasting_glucose_mg_dl": 102.0,
            "postprandial_1h_mg_dl": 184.0,
            "postprandial_2h_mg_dl": 152.0,
            "ogtt_75g_flag": True,
            "tsh_miu_l": 2.4,
            "gdm_risk_tier": "gdm_insulin_review",
            "dietary_adherence_score": 78.0,
        }
    ]

    facility_readiness = [
        {
            "facility_id": "fac-mcgann-shivamogga",
            "facility_name": "McGann District Hospital & NICU, Shivamogga",
            "taluk": "Shivamogga",
            "available_delivery_beds": 14,
            "available_nicu_warmers": 6,
            "o_negative_units": 8,
            "mgso4_vials_ready": 42,
            "blood_bank_active": True,
            "updated_at": iso(now),
        },
        {
            "facility_id": "fac-thirthahalli-phc",
            "facility_name": "Thirthahalli Taluk PHC",
            "taluk": "Thirthahalli",
            "available_delivery_beds": 4,
            "available_nicu_warmers": 1,
            "o_negative_units": 2,
            "mgso4_vials_ready": 18,
            "blood_bank_active": False,
            "updated_at": iso(now),
        },
    ]

    ambulance_dispatches = [
        {
            "id": "seed-disp-lakshmi",
            "patient_id": "pat-lakshmi",
            "alert_id": "seed-alert-lakshmi",
            "created_at": iso(now - timedelta(minutes=5)),
            "origin_village": "Anandapura (Sagara Taluk)",
            "target_facility_name": "McGann District Hospital & NICU, Shivamogga",
            "facility_tier": "district_tertiary_nicu",
            "estimated_eta_minutes": 42,
            "monsoon_hazard_level": "heavy_rain_slip",
            "route_notes": "Agumbe/Sagara monsoon corridor active; Tunga bridge clear for 108 ALS.",
            "ambulance_assigned": "108 ALS • KA-14-G-1084",
            "status": "dispatched",
        }
    ]

    asha_field_visits = [
        {
            "id": "seed-visit-lakshmi",
            "asha_worker_id": "asha_kavitha_thirthahalli",
            "asha_worker_name": "Kavitha (Thirthahalli PHC)",
            "patient_id": "pat-lakshmi",
            "patient_name": "Lakshmi Devadiga",
            "village": "Anandapura",
            "visited_at": iso(now - timedelta(minutes=30)),
            "sync_transport": "supabase_direct",
            "completed_screenings": ["BP & SpO2 Vitals", "Doppler NST", "Camera PPG"],
            "doctor_instruction_acked": True,
            "notes": "Seeded live household check-in with +35 mmHg BP drift.",
        }
    ]

    hr_anomaly_alerts = [
        {
            "id": "seed-hr-lakshmi",
            "patient_id": "pat-lakshmi",
            "current_bpm": 102.0,
            "baseline_bpm_7d": 79.0,
            "trend_direction": "rising",
            "anomaly_score": 0.87,
            "pattern_type": "SUSTAINED_TACHYCARDIA_DRIFT",
            "explanation": "Resting maternal HR elevated +23 bpm above 7-day personal baseline.",
            "heart_rate_bpm": 102.0,
            "baseline_hr_bpm": 79.0,
            "z_score": 3.1,
            "anomaly_type": "SUSTAINED_TACHYCARDIA_DRIFT",
            "severity": "high",
            "summary": "Resting maternal HR elevated +23 bpm above 7-day personal baseline.",
            "acknowledged": False,
            "recorded_at": iso(now),
        }
    ]

    medmesh_alerts = [
        {
            "alert_id": "seed-alert-lakshmi",
            "patient_id": "pat-lakshmi",
            "recorded_by_user_id": "asha_kavitha_thirthahalli",
            "district": "Sagara CHC",
            "device_id": "esp32-band-lakshmi",
            "alert_type": "PREECLAMPSIA_IUGR_ESCALATION",
            "risk_score": 88.0,
            "severity": "critical",
            "priority_tier": "P0",
            "systolic_bp": 146.0,
            "diastolic_bp": 94.0,
            "heart_rate": 102.0,
            "spo2": 95.5,
            "temperature": 36.9,
            "hop_count": 1,
            "notes": "Lakshmi Devadiga: BP 146/94 + Asymmetric IUGR (<10th pct).",
            "acknowledged": False,
            "recorded_at": iso(now),
        }
    ]

    return {
        "profiles": ("id", profiles),
        "vitals_logs": ("id", vitals_logs),
        "digital_twin_forecasts": ("id", digital_twin_forecasts),
        "fetal_womb_twin_snapshots": ("id", fetal_womb_twin_snapshots),
        "anemia_screenings": ("id", anemia_screenings),
        "doppler_nst_strips": ("id", doppler_nst_strips),
        "pph_shock_assessments": ("id", pph_shock_assessments),
        "metabolic_glycemic_logs": ("id", metabolic_glycemic_logs),
        "facility_readiness": ("facility_id", facility_readiness),
        "ambulance_dispatches": ("id", ambulance_dispatches),
        "asha_field_visits": ("id", asha_field_visits),
        "hr_anomaly_alerts": ("id", hr_anomaly_alerts),
        "medmesh_alerts": ("alert_id", medmesh_alerts),
    }


def upsert_supabase_table(
    supabase_url: str,
    service_key: str,
    table: str,
    rows: list[dict],
    conflict_col: str = "id",
) -> None:
    if not rows:
        return
    all_keys = list(dict.fromkeys(k for r in rows for k in r.keys()))
    normalized = [{k: r.get(k, None) for k in all_keys} for r in rows]
    body = json.dumps(normalized, default=str).encode("utf-8")
    query = f"?on_conflict={urllib.parse.quote(conflict_col)}" if conflict_col else ""
    endpoint = f"{supabase_url.rstrip('/')}/rest/v1/{table}{query}"
    req = urllib.request.Request(
        endpoint,
        data=body,
        method="POST",
        headers={
            "apikey": service_key,
            "Authorization": f"Bearer {service_key}",
            "Content-Type": "application/json",
            "Prefer": "resolution=merge-duplicates,return=minimal",
        },
    )
    try:
        with urllib.request.urlopen(req, timeout=20) as resp:
            print(f"[OK] {table}: HTTP {resp.status} ({len(normalized)} rows)")
    except urllib.error.HTTPError as exc:
        err_body = exc.read().decode("utf-8", errors="replace")
        print(f"[ERR] {table}: HTTP {exc.code} {err_body}")
        raise



def push_firebase_live_alert(firebase_url: str, alert: dict) -> None:
    project_id = os.getenv("FIREBASE_PROJECT_ID", "chiguru-b538b").strip() or "chiguru-b538b"
    doc_id = str(alert.get("patient_id") or alert.get("id") or "live_alert")
    endpoint = (
        f"https://firestore.googleapis.com/v1/projects/{project_id}"
        f"/databases/(default)/documents/live_alerts/{urllib.parse.quote(doc_id)}"
    )

    def _to_fs_val(v):
        if v is None:
            return {"nullValue": None}
        if isinstance(v, bool):
            return {"booleanValue": v}
        if isinstance(v, int):
            return {"integerValue": str(v)}
        if isinstance(v, float):
            return {"doubleValue": v}
        return {"stringValue": str(v)}

    fields = {str(k): _to_fs_val(v) for k, v in alert.items()}
    body = json.dumps({"fields": fields}).encode("utf-8")
    req = urllib.request.Request(
        endpoint,
        data=body,
        method="PATCH",
        headers={"Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(req, timeout=15) as resp:
            print(f"[OK] Firestore live_alerts/{doc_id}: HTTP {resp.status}")
    except urllib.error.HTTPError as exc:
        err_body = exc.read().decode("utf-8", errors="replace")
        print(f"[ERR] Firestore live_alerts/{doc_id}: HTTP {exc.code} {err_body}")
        raise



def main() -> int:
    parser = argparse.ArgumentParser(description="Seed Chiguru live Supabase + Firebase DB.")
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Validate and print row counts without calling network endpoints.",
    )
    args = parser.parse_args()

    load_env_files()
    now = datetime.now(timezone.utc)
    payloads = build_seed_payloads(now)

    if args.dry_run:
        for table, (_, rows) in payloads.items():
            print(f"[DRY-RUN] {table}: {len(rows)} row(s)")
        return 0

    supabase_url = os.getenv("SUPABASE_URL", "").strip()
    service_key = os.getenv("SUPABASE_SERVICE_ROLE_KEY", "").strip()
    firebase_url = os.getenv("FIREBASE_DATABASE_URL", "").strip()

    if not supabase_url or not service_key:
        print("Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY in environment/.env.")
        return 1

    for table, (conflict_col, rows) in payloads.items():
        try:
            upsert_supabase_table(
                supabase_url=supabase_url,
                service_key=service_key,
                table=table,
                conflict_col=conflict_col,
                rows=rows,
            )
            print(f"[OK] Upserted {len(rows)} row(s) -> {table}")
        except urllib.error.HTTPError as exc:
            err_body = exc.read().decode("utf-8", errors="ignore")
            print(f"[ERR] {table}: HTTP {exc.code} {err_body}")
            return 1

    if firebase_url:
        _, alerts = payloads["medmesh_alerts"]
        for alert in alerts:
            push_firebase_live_alert(firebase_url=firebase_url, alert=alert)
        print(f"[OK] Pushed {len(alerts)} live alert(s) -> Firebase RTDB")

    print("Chiguru cloud database seeding complete.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
