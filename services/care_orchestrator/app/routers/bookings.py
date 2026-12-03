"""Clinical Appointments & Lab Bookings API endpoints."""

from __future__ import annotations

import uuid
from fastapi import APIRouter, HTTPException

from app.clients import store
from app.schemas import (
    CareAppointmentCreate,
    CareAppointmentOut,
    CareAppointmentStatusUpdate,
    LabTestBookingCreate,
    LabTestBookingOut,
    LabTestResultUpdate,
)

router = APIRouter(prefix="/api/v1/bookings", tags=["bookings"])


@router.post("/appointments", response_model=CareAppointmentOut)
async def create_appointment(payload: CareAppointmentCreate) -> CareAppointmentOut:
    appt_id = f"appt_{uuid.uuid4().hex[:12]}"
    out = CareAppointmentOut(
        id=appt_id,
        patient_id=payload.patient_id,
        doctor_id=payload.doctor_id,
        facility_name=payload.facility_name,
        scheduled_at=payload.scheduled_at,
        consultation_type=payload.consultation_type,
        status="requested",
        attached_vitals_summary=payload.attached_vitals_summary,
        doctor_notes=payload.doctor_notes,
    )
    row = out.model_dump(mode="json")
    store.appointments[appt_id] = row
    await store.insert_supabase("care_appointments", row)
    return out


@router.get("/appointments/{patient_id}", response_model=list[CareAppointmentOut])
async def list_patient_appointments(patient_id: str) -> list[CareAppointmentOut]:
    return [
        CareAppointmentOut(**row)
        for row in store.appointments.values()
        if row.get("patient_id") == patient_id
    ]


@router.patch("/appointments/{appointment_id}/status", response_model=CareAppointmentOut)
async def update_appointment_status(
    appointment_id: str,
    payload: CareAppointmentStatusUpdate,
) -> CareAppointmentOut:
    row = store.appointments.get(appointment_id)
    if not row:
        raise HTTPException(status_code=404, detail="Appointment not found")
    row["status"] = payload.status
    if payload.doctor_notes is not None:
        row["doctor_notes"] = payload.doctor_notes
    await store.insert_supabase("care_appointments", row)
    return CareAppointmentOut(**row)


@router.post("/labs", response_model=LabTestBookingOut)
async def create_lab_booking(payload: LabTestBookingCreate) -> LabTestBookingOut:
    lab_id = f"lab_{uuid.uuid4().hex[:12]}"
    out = LabTestBookingOut(
        id=lab_id,
        patient_id=payload.patient_id,
        ordered_by_doctor_id=payload.ordered_by_doctor_id,
        test_panel_name=payload.test_panel_name,
        collection_mode=payload.collection_mode,
        scheduled_date=payload.scheduled_date,
        status="booked",
        result_summary=None,
        abnormal_flag=False,
    )
    row = out.model_dump(mode="json")
    store.lab_bookings[lab_id] = row
    await store.insert_supabase("lab_test_bookings", row)
    return out


@router.get("/labs/{patient_id}", response_model=list[LabTestBookingOut])
async def list_patient_labs(patient_id: str) -> list[LabTestBookingOut]:
    return [
        LabTestBookingOut(**row)
        for row in store.lab_bookings.values()
        if row.get("patient_id") == patient_id
    ]


@router.patch("/labs/{lab_id}/result", response_model=LabTestBookingOut)
async def update_lab_result(
    lab_id: str,
    payload: LabTestResultUpdate,
) -> LabTestBookingOut:
    row = store.lab_bookings.get(lab_id)
    if not row:
        raise HTTPException(status_code=404, detail="Lab booking not found")

    abnormal = bool(payload.abnormal_flag)
    reasons: list[str] = []
    if payload.hb_g_dl is not None and payload.hb_g_dl < 11.0:
        abnormal = True
        reasons.append(f"Low Hb {payload.hb_g_dl} g/dL (< 11.0)")
    if payload.ogtt_2h_mg_dl is not None and payload.ogtt_2h_mg_dl >= 140.0:
        abnormal = True
        reasons.append(f"Elevated 2h OGTT {payload.ogtt_2h_mg_dl} mg/dL (>= 140)")
    if payload.urine_proteinuria is True:
        abnormal = True
        reasons.append("Positive urine proteinuria")

    row["status"] = payload.status
    row["result_summary"] = payload.result_summary
    row["abnormal_flag"] = abnormal
    await store.insert_supabase("lab_test_bookings", row)

    if abnormal:
        note = (
            f"Abnormal lab result for {row['test_panel_name']}: "
            f"{'; '.join(reasons) if reasons else payload.result_summary}"
        )
        store.doctor_notifications.append(
            {
                "type": "abnormal_lab_result",
                "lab_id": lab_id,
                "patient_id": row["patient_id"],
                "doctor_id": row.get("ordered_by_doctor_id"),
                "message": note,
            }
        )
        await store.dispatch_urgent_alert(
            alert_id=f"lab_alert_{uuid.uuid4().hex[:10]}",
            patient_id=row["patient_id"],
            district="shivamogga",
            alert_type="abnormal_lab_result",
            notes=note,
            assigned_doctor_id=row.get("ordered_by_doctor_id"),
        )

    return LabTestBookingOut(**row)
