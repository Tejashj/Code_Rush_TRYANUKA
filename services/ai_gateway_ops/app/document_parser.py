from __future__ import annotations

import re
import tempfile
from pathlib import Path
from typing import Optional

from .schemas import (
    CLINICAL_DISCLAIMER,
    LabValues,
    MedicationItem,
    PrescriptionAuditSchema,
)

# Pregnancy drug safety lookup (FDA / WHO / FOGSI maternal safety tiers)
_TERATOGENIC_OR_CONTRAINDICATED: dict[str, str] = {
    "misoprostol": "Contraindicated in ongoing pregnancy (uterotonic / abortifacient risk).",
    "sodium valproate": "Contraindicated in pregnancy (neural tube defect risk).",
    "valproate": "Contraindicated in pregnancy (neural tube defect risk).",
    "methotrexate": "Contraindicated in pregnancy (teratogenic antifolate).",
    "isotretinoin": "Contraindicated in pregnancy (severe teratogenicity).",
    "enalapril": "Contraindicated in Trimester 2/3 (ACE inhibitor fetal renal toxicity).",
    "losartan": "Contraindicated in Trimester 2/3 (ARB fetal renal toxicity).",
    "warfarin": "Contraindicated in pregnancy (teratogenic; switch to LMWH).",
    "tetracycline": "Contraindicated after T1 (fetal dental/bone staining).",
    "doxycycline": "Contraindicated in pregnancy (fetal bone/teeth effects).",
}

_CAUTION_BY_TRIMESTER: dict[str, tuple[set[int], str]] = {
    "ibuprofen": ({3}, "Avoid NSAIDs in Trimester 3 (premature ductus arteriosus closure)."),
    "diclofenac": ({3}, "Avoid NSAIDs in Trimester 3 (premature ductus arteriosus closure)."),
    "aspirin": ({3}, "High-dose aspirin requires OBG review in Trimester 3; low-dose 75-150mg only if prescribed for PE prophylaxis."),
    "ciprofloxacin": ({1, 2, 3}, "Fluoroquinolone caution in pregnancy; prefer pregnancy-safe beta-lactam."),
}

_KNOWN_SAFE_MEDS: set[str] = {
    "labetalol",
    "nifedipine",
    "methyldopa",
    "iron sucrose",
    "ferrous sulfate",
    "folic acid",
    "ifa",
    "calcium",
    "insulin",
    "metformin",
    "thyroxine",
    "levothyroxine",
    "paracetamol",
    "acetaminophen",
    "magnesium sulfate",
    "mgso4",
}


def _try_docling_extract(file_bytes: bytes, filename: str) -> Optional[str]:
    """Attempt layout-aware extraction via Docling when binary PDF/image is uploaded."""
    ext = Path(filename).suffix.lower()
    if ext in {".txt", ".md", ".csv", ".json"}:
        return file_bytes.decode("utf-8", errors="ignore")

    try:
        from docling.document_converter import DocumentConverter  # type: ignore

        with tempfile.NamedTemporaryFile(suffix=ext or ".pdf", delete=False) as tmp:
            tmp.write(file_bytes)
            tmp_path = Path(tmp.name)
        try:
            converter = DocumentConverter()
            result = converter.convert(str(tmp_path))
            markdown = result.document.export_to_markdown()
            if markdown and markdown.strip():
                return markdown
        finally:
            tmp_path.unlink(missing_ok=True)
    except Exception:
        return None
    return None


def _extract_lab_values(text: str) -> LabValues:
    hb_match = re.search(r"(?:hb|hemoglobin)\s*[:=\-]?\s*(\d+(?:\.\d+)?)", text, re.I)
    ogtt_match = re.search(
        r"(?:ogtt|2h\s*pp|postprandial)\s*[:=\-]?\s*(\d+(?:\.\d+)?)", text, re.I
    )
    fasting_match = re.search(
        r"(?:fasting\s*(?:glucose|sugar|fbs)?)\s*[:=\-]?\s*(\d+(?:\.\d+)?)", text, re.I
    )
    tsh_match = re.search(r"(?:tsh)\s*[:=\-]?\s*(\d+(?:\.\d+)?)", text, re.I)
    urine_match = re.search(
        r"(?:urine\s*protein|albumin)\s*[:=\-]?\s*(\+{1,4}|trace|nil|negative|positive|\d+\s*mg/dl)",
        text,
        re.I,
    )
    return LabValues(
        hb_gdl=float(hb_match.group(1)) if hb_match else None,
        ogtt_2h_mg_dl=float(ogtt_match.group(1)) if ogtt_match else None,
        fasting_glucose_mg_dl=float(fasting_match.group(1)) if fasting_match else None,
        tsh_miu_l=float(tsh_match.group(1)) if tsh_match else None,
        urine_protein=urine_match.group(1) if urine_match else None,
    )


def _extract_medications(text: str, trimester: int) -> list[MedicationItem]:
    meds: list[MedicationItem] = []
    seen_names: set[str] = set()
    all_keywords = (
        list(_TERATOGENIC_OR_CONTRAINDICATED.keys())
        + list(_CAUTION_BY_TRIMESTER.keys())
        + list(_KNOWN_SAFE_MEDS)
    )

    for line in text.splitlines():
        clean_line = line.strip()
        if not clean_line:
            continue
        lower_line = clean_line.lower()
        for med_key in all_keywords:
            if re.search(rf"\b{re.escape(med_key)}\b", lower_line):
                if med_key in seen_names:
                    continue
                seen_names.add(med_key)

                dosage_match = re.search(
                    r"(\d+(?:\.\d+)?\s*(?:mg|mcg|g|ml|iu|units))", clean_line, re.I
                )
                freq_match = re.search(
                    r"\b(OD|BD|TDS|QID|HS|SOS|once daily|twice daily|thrice daily)\b",
                    clean_line,
                    re.I,
                )

                tier = "safe"
                warning: Optional[str] = None
                if med_key in _TERATOGENIC_OR_CONTRAINDICATED:
                    tier = "contraindicated"
                    warning = _TERATOGENIC_OR_CONTRAINDICATED[med_key]
                elif med_key in _CAUTION_BY_TRIMESTER:
                    caution_trimesters, msg = _CAUTION_BY_TRIMESTER[med_key]
                    if trimester in caution_trimesters:
                        tier = "caution"
                        warning = msg

                meds.append(
                    MedicationItem(
                        name=med_key.title(),
                        dosage=dosage_match.group(1) if dosage_match else "Unspecified",
                        frequency=freq_match.group(1).upper() if freq_match else "Unspecified",
                        trimester_safety_tier=tier,  # type: ignore[arg-type]
                        warning=warning,
                    )
                )
    return meds


class ClinicalDocumentParser:
    """Stack #4: Layout-aware Docling parser + structured clinical fallback."""

    def parse(
        self,
        *,
        raw_text: Optional[str] = None,
        file_bytes: Optional[bytes] = None,
        filename: str = "clinical_doc.txt",
        patient_id: Optional[str] = None,
        trimester: int = 2,
    ) -> PrescriptionAuditSchema:
        backend = "structured_fallback"
        extracted_text = (raw_text or "").strip()

        if file_bytes:
            docling_text = _try_docling_extract(file_bytes, filename)
            if docling_text:
                extracted_text = docling_text
                backend = (
                    "plain_text"
                    if Path(filename).suffix.lower() in {".txt", ".md", ".csv", ".json"}
                    else "docling"
                )
            elif not extracted_text:
                extracted_text = file_bytes.decode("utf-8", errors="ignore")

        meds = _extract_medications(extracted_text, trimester)
        labs = _extract_lab_values(extracted_text)

        warnings: list[str] = [
            f"{m.name}: {m.warning}" for m in meds if m.warning is not None
        ]
        if labs.hb_gdl is not None and labs.hb_gdl < 7.0:
            warnings.append(
                f"Critical Anemia Lab: Hb {labs.hb_gdl:.1f} g/dL (< 7.0 g/dL) — P0 escalation required."
            )
        elif labs.hb_gdl is not None and labs.hb_gdl < 10.0:
            warnings.append(
                f"Moderate Anemia Lab: Hb {labs.hb_gdl:.1f} g/dL — evaluate IV Iron Sucrose."
            )
        if labs.ogtt_2h_mg_dl is not None and labs.ogtt_2h_mg_dl >= 140.0:
            warnings.append(
                f"DIPSI GDM Positive: 2h OGTT {labs.ogtt_2h_mg_dl:.0f} mg/dL (>= 140 mg/dL)."
            )
        if labs.tsh_miu_l is not None and labs.tsh_miu_l >= 3.0:
            warnings.append(
                f"Elevated Pregnancy TSH: {labs.tsh_miu_l:.2f} mIU/L (>= 3.0)."
            )
        if labs.urine_protein and labs.urine_protein.lower() not in {"nil", "negative"}:
            warnings.append(
                f"Proteinuria Detected ({labs.urine_protein}) — screen for preeclampsia."
            )

        has_contraindicated = any(
            m.trimester_safety_tier == "contraindicated" for m in meds
        )
        overall_status = (
            "contraindicated_alert"
            if has_contraindicated
            else ("review_required" if warnings else "safe")
        )

        return PrescriptionAuditSchema(
            patient_id=patient_id,
            trimester=trimester,
            medications=meds,
            lab_values=labs,
            overall_safety_status=overall_status,  # type: ignore[arg-type]
            safety_warnings=warnings,
            clinical_disclaimer=CLINICAL_DISCLAIMER,
            parser_backend=backend,
        )
