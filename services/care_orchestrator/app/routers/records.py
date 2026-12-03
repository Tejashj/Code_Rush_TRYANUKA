"""Prescription & Lab Report OCR Guardrail Parser."""

from __future__ import annotations

import re
from fastapi import APIRouter

from app.agents.guardrails import get_trimester
from app.schemas import DrugSafetyFinding, OcrAnalyzeRequest, OcrAnalyzeResponse

router = APIRouter(prefix="/api/v1/records", tags=["records-ocr"])

ALWAYS_CONTRAINDICATED: dict[str, str] = {
    "enalapril": "Teratogenic ACE inhibitor — risk of fetal renal dysplasia & oligohydramnios.",
    "lisinopril": "Teratogenic ACE inhibitor — contraindicated in all trimesters.",
    "ramipril": "Teratogenic ACE inhibitor — contraindicated in all trimesters.",
    "losartan": "Teratogenic ARB — contraindicated in pregnancy.",
    "telmisartan": "Teratogenic ARB — contraindicated in pregnancy.",
    "valproate": "High teratogenic risk (neural tube defects) — contraindicated in pregnancy.",
    "sodium valproate": "High teratogenic risk (neural tube defects) — contraindicated in pregnancy.",
    "isotretinoin": "Severe teratogen — strictly contraindicated in pregnancy.",
    "methotrexate": "Folic acid antagonist teratogen — strictly contraindicated.",
    "warfarin": "Teratogenic anticoagulant — avoid; consult OB-GYN for LMWH.",
    "misoprostol": "Uterotonic — contraindicated for routine antenatal use.",
}

T3_CONTRAINDICATED_NSAIDS: dict[str, str] = {
    "ibuprofen": "NSAID in Trimester 3 risks premature ductus arteriosus closure & oligohydramnios.",
    "diclofenac": "NSAID in Trimester 3 risks premature ductus arteriosus closure & oligohydramnios.",
    "naproxen": "NSAID in Trimester 3 risks premature ductus arteriosus closure.",
    "indomethacin": "NSAID in Trimester 3 risks premature ductus arteriosus closure.",
    "ketorolac": "NSAID contraindicated in Trimester 3.",
    "aceclofenac": "NSAID contraindicated in Trimester 3.",
}


def analyze_ocr_text(req: OcrAnalyzeRequest) -> OcrAnalyzeResponse:
    trimester = get_trimester(req.gestational_week)
    text_lower = req.ocr_text.lower()
    findings: list[DrugSafetyFinding] = []
    seen: set[str] = set()

    for drug, reason in ALWAYS_CONTRAINDICATED.items():
        if re.search(rf"\b{re.escape(drug)}\b", text_lower) and drug not in seen:
            seen.add(drug)
            findings.append(
                DrugSafetyFinding(
                    medication=drug,
                    severity="contraindicated",
                    reason=reason,
                )
            )

    for drug, reason in T3_CONTRAINDICATED_NSAIDS.items():
        if re.search(rf"\b{re.escape(drug)}\b", text_lower) and drug not in seen:
            seen.add(drug)
            if trimester == 3:
                findings.append(
                    DrugSafetyFinding(
                        medication=drug,
                        severity="contraindicated",
                        reason=reason,
                    )
                )
            else:
                findings.append(
                    DrugSafetyFinding(
                        medication=drug,
                        severity="caution",
                        reason=f"NSAID detected in Trimester {trimester}; use only if explicitly prescribed.",
                    )
                )

    requires_review = any(f.severity == "contraindicated" for f in findings)
    conditions_str = ", ".join(req.active_conditions) if req.active_conditions else "none documented"
    flagged_names = ", ".join(f.medication for f in findings) if findings else "none"

    summary_lines = [
        f"1. Patient {req.patient_id} | Gestational Week {req.gestational_week} (Trimester {trimester}) | Active conditions: {conditions_str}.",
        f"2. OCR Guardrail Scan: {len(findings)} medication alert(s) detected ({flagged_names}).",
        f"3. Clinical Risk Status: {'URGENT CONTRAINDICATION — hold/replace flagged drug(s)' if requires_review else 'No absolute trimester contraindication detected'}.",
        "4. Recommended Handoff: Verify full prescription/lab values with PHC Medical Officer / OB-GYN prior to dispensing.",
    ]

    return OcrAnalyzeResponse(
        patient_id=req.patient_id,
        gestational_week=req.gestational_week,
        trimester=trimester,
        contraindications_found=findings,
        handoff_summary_4lines=summary_lines,
        requires_doctor_review=requires_review,
    )


@router.post("/analyze-ocr", response_model=OcrAnalyzeResponse)
async def analyze_ocr_record(req: OcrAnalyzeRequest) -> OcrAnalyzeResponse:
    """Analyze prescription/lab OCR text for trimester drug contraindications."""
    return analyze_ocr_text(req)
