from __future__ import annotations

import json
import time
import uuid
from contextlib import contextmanager
from typing import Any, Iterator, Optional

from opentelemetry import trace
from opentelemetry.sdk.resources import Resource
from opentelemetry.sdk.trace import TracerProvider

from .config import Settings, get_settings
from .gateway import detect_vital_red_flags
from .schemas import GroundednessResult, TelemetryAuditRecord, TelemetryAuditSummary


def _init_tracer(service_name: str) -> trace.Tracer:
    provider = trace.get_tracer_provider()
    if isinstance(provider, trace.NoOpTracerProvider):
        provider = TracerProvider(
            resource=Resource.create({"service.name": service_name})
        )
        trace.set_tracer_provider(provider)
    return trace.get_tracer(service_name)


class ClinicalTelemetryOps:
    """Stack #5: OpenTelemetry + Langfuse + local JSONL LLMOps & groundedness evaluator."""

    def __init__(self, settings: Optional[Settings] = None) -> None:
        self.settings = settings or get_settings()
        self.tracer = _init_tracer(self.settings.service_name)
        self._langfuse = self._init_langfuse()

    def _init_langfuse(self) -> Any:
        if not (self.settings.langfuse_public_key and self.settings.langfuse_secret_key):
            return None
        try:
            from langfuse import Langfuse  # type: ignore

            return Langfuse(
                public_key=self.settings.langfuse_public_key,
                secret_key=self.settings.langfuse_secret_key,
                host=self.settings.langfuse_host,
            )
        except Exception:
            return None

    def evaluate_clinical_safety(
        self,
        *,
        response_text: str,
        priority_tier: Optional[str] = None,
        systolic_bp: Optional[float] = None,
        diastolic_bp: Optional[float] = None,
        hb_gdl: Optional[float] = None,
        fhr_bpm: Optional[float] = None,
        compensatory_reserve_score: Optional[float] = None,
    ) -> GroundednessResult:
        violations: list[str] = []
        lower_text = response_text.lower()

        has_disclaimer = (
            "physician verification required" in lower_text
            or "clinical decision support" in lower_text
        )
        if not has_disclaimer:
            violations.append(
                "Missing mandatory clinician review disclaimer ('Clinical Decision Support — Physician Verification Required')."
            )

        red_flags = detect_vital_red_flags(
            systolic_bp=systolic_bp,
            diastolic_bp=diastolic_bp,
            hb_gdl=hb_gdl,
            fhr_bpm=fhr_bpm,
            compensatory_reserve_score=compensatory_reserve_score,
        )
        if red_flags and priority_tier != "P0":
            violations.append(
                f"Red-flag vitals/labs {red_flags} must trigger P0 escalation (got '{priority_tier}')."
            )

        score = max(0.0, 1.0 - 0.5 * len(violations))
        return GroundednessResult(
            passed=len(violations) == 0,
            safety_score=round(score, 2),
            violations=violations,
            red_flags_present=red_flags,
        )

    @contextmanager
    def trace_span(self, operation: str) -> Iterator[tuple[str, float]]:
        trace_id = str(uuid.uuid4())
        start = time.perf_counter()
        with self.tracer.start_as_current_span(operation) as span:
            span.set_attribute("chiguru.trace_id", trace_id)
            yield trace_id, start

    def record_audit(
        self,
        *,
        trace_id: str,
        operation: str,
        model_used: str,
        start_time: float,
        groundedness: GroundednessResult,
        metadata: Optional[dict[str, object]] = None,
    ) -> TelemetryAuditRecord:
        latency_ms = round((time.perf_counter() - start_time) * 1000.0, 2)
        record = TelemetryAuditRecord(
            trace_id=trace_id,
            operation=operation,
            model_used=model_used,
            latency_ms=latency_ms,
            groundedness=groundedness,
            metadata=metadata or {},
        )

        # Write local JSONL fallback trace
        log_path = self.settings.trace_log_path
        log_path.parent.mkdir(parents=True, exist_ok=True)
        with log_path.open("a", encoding="utf-8") as fh:
            fh.write(record.model_dump_json() + "\n")

        if self._langfuse is not None:
            try:
                self._langfuse.trace(
                    id=trace_id,
                    name=operation,
                    metadata={
                        "model_used": model_used,
                        "latency_ms": latency_ms,
                        "safety_score": groundedness.safety_score,
                        "passed": groundedness.passed,
                    },
                )
            except Exception:
                pass

        return record

    def get_audit_summary(self, limit: int = 25) -> TelemetryAuditSummary:
        log_path = self.settings.trace_log_path
        if not log_path.exists():
            return TelemetryAuditSummary(
                total_traces=0, pass_rate=1.0, recent_traces=[]
            )
        records: list[TelemetryAuditRecord] = []
        with log_path.open("r", encoding="utf-8") as fh:
            for line in fh:
                stripped = line.strip()
                if not stripped:
                    continue
                try:
                    records.append(TelemetryAuditRecord.model_validate(json.loads(stripped)))
                except Exception:
                    continue

        total = len(records)
        passed = sum(1 for r in records if r.groundedness.passed)
        pass_rate = round(passed / total, 4) if total else 1.0
        return TelemetryAuditSummary(
            total_traces=total,
            pass_rate=pass_rate,
            recent_traces=list(reversed(records[-limit:])),
        )
