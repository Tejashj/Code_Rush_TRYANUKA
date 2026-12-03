"""Maternal Immunization Tracker & Automated SMS Reminder Drafter."""

from __future__ import annotations

from datetime import date, datetime, timezone
from typing import Optional
from fastapi import APIRouter, HTTPException, Query

from app.clients import store
from app.schemas import AdministerImmunizationRequest, MaternalImmunizationOut

router = APIRouter(prefix="/api/v1/immunizations", tags=["immunizations"])


def compute_gestational_week(
    *,
    lmp_date: Optional[date] = None,
    edd_date: Optional[date] = None,
    reference_date: Optional[date] = None,
) -> int:
    today = reference_date or datetime.now(timezone.utc).date()
    if lmp_date is not None:
        days = (today - lmp_date).days
        return max(1, min(42, days // 7))
    if edd_date is not None:
        days_remaining = (edd_date - today).days
        gestational_days = 280 - days_remaining
        return max(1, min(42, gestational_days // 7))
    return 16


def build_immunization_schedule(
    *,
    patient_id: str,
    current_week: int,
    prior_tt_within_3_years: bool = False,
) -> list[dict]:
    schedule_spec = (
        [("TT_BOOSTER", 16)]
        if prior_tt_within_3_years
        else [("TT_1", 16), ("TT_2", 20)]
    )
    schedule_spec.extend([("INFLUENZA", 26), ("TDAP", 28)])

    records: list[dict] = []
    for code, due_week in schedule_spec:
        rec_id = f"imm_{patient_id}_{code.lower()}"
        if rec_id in store.immunizations:
            records.append(store.immunizations[rec_id])
            continue

        if current_week > due_week + 2:
            status = "overdue"
        elif current_week >= due_week - 1:
            status = "due_now"
        else:
            status = "upcoming"

        row = {
            "id": rec_id,
            "patient_id": patient_id,
            "vaccine_code": code,
            "due_gestational_week": due_week,
            "status": status,
            "administered_date": None,
            "administered_by_facility": None,
            "batch_number": None,
            "sms_reminder_drafted": None,
        }
        store.immunizations[rec_id] = row
        records.append(row)
    return records


def draft_immunization_sms(
    *,
    vaccine_code: str,
    facility: str,
    batch_number: str,
    language: str,
    next_vaccine_code: Optional[str] = None,
    next_due_week: Optional[int] = None,
) -> str:
    if language == "kn":
        msg = (
            f"ಚಿಗುರು ಆರೋಗ್ಯ ಸಂದೇಶ: {facility} ನಲ್ಲಿ {vaccine_code} ಲಸಿಕೆ (ಬ್ಯಾಚ್: {batch_number}) "
            "ಯಶಸ್ವಿಯಾಗಿ ನೀಡಲಾಗಿದೆ."
        )
        if next_vaccine_code and next_due_week:
            msg += f" ಮುಂದಿನ ಲಸಿಕೆ: {next_vaccine_code} ({next_due_week}ನೇ ವಾರದಲ್ಲಿ)."
        return msg
    if language == "hi":
        msg = (
            f"चिगुरु स्वास्थ्य संदेश: {facility} में {vaccine_code} टीका (बैच: {batch_number}) "
            "सफलतापूर्वक लगाया गया।"
        )
        if next_vaccine_code and next_due_week:
            msg += f" अगला टीका: {next_vaccine_code} (सप्ताह {next_due_week} में)।"
        return msg

    msg = (
        f"Chiguru ANC Update: {vaccine_code} administered at {facility} "
        f"(Batch: {batch_number})."
    )
    if next_vaccine_code and next_due_week:
        msg += f" Next due: {next_vaccine_code} at gestational week {next_due_week}."
    return msg


@router.get("/{patient_id}", response_model=list[MaternalImmunizationOut])
async def get_patient_immunizations(
    patient_id: str,
    lmp_date: Optional[date] = Query(default=None),
    edd_date: Optional[date] = Query(default=None),
    gestational_week: Optional[int] = Query(default=None, ge=1, le=42),
    prior_tt_within_3_years: bool = Query(default=False),
) -> list[MaternalImmunizationOut]:
    week = (
        gestational_week
        if gestational_week is not None
        else compute_gestational_week(lmp_date=lmp_date, edd_date=edd_date)
    )
    rows = build_immunization_schedule(
        patient_id=patient_id,
        current_week=week,
        prior_tt_within_3_years=prior_tt_within_3_years,
    )
    return [MaternalImmunizationOut(**r) for r in rows]


@router.post("/{immunization_id}/administer", response_model=MaternalImmunizationOut)
async def administer_immunization(
    immunization_id: str,
    payload: AdministerImmunizationRequest,
) -> MaternalImmunizationOut:
    row = store.immunizations.get(immunization_id)
    if not row:
        raise HTTPException(status_code=404, detail="Immunization record not found")

    admin_dt = payload.administered_date or datetime.now(timezone.utc)
    patient_records = sorted(
        [
            r
            for r in store.immunizations.values()
            if r.get("patient_id") == row["patient_id"]
            and r.get("id") != immunization_id
            and r.get("status") != "administered"
        ],
        key=lambda r: r["due_gestational_week"],
    )
    next_rec = patient_records[0] if patient_records else None

    sms_draft = draft_immunization_sms(
        vaccine_code=row["vaccine_code"],
        facility=payload.administered_by_facility,
        batch_number=payload.batch_number,
        language=payload.language,
        next_vaccine_code=next_rec["vaccine_code"] if next_rec else None,
        next_due_week=next_rec["due_gestational_week"] if next_rec else None,
    )

    row["status"] = "administered"
    row["administered_date"] = admin_dt.isoformat()
    row["administered_by_facility"] = payload.administered_by_facility
    row["batch_number"] = payload.batch_number
    row["sms_reminder_drafted"] = sms_draft

    await store.insert_supabase("maternal_immunizations", row)
    return MaternalImmunizationOut(**row)
