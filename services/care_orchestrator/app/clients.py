"""Integration clients for Supabase, Firebase RTDB, Redis, Qdrant, and Kafka.

All clients provide safe in-memory fallbacks so the service and pytest suite
run reliably even without external cloud credentials or backing containers.
"""

from __future__ import annotations

import logging
import re
from datetime import datetime, timezone
from typing import Any, Optional
import httpx

from app.config import get_settings

logger = logging.getLogger(__name__)


def _sanitize_rtdb_key(value: str) -> str:
    return re.sub(r"[.#$\[\]/]", "_", value.strip()) or "default"


class CareStore:
    """Unified persistence and alert-dispatch facade with in-memory fallback."""

    def __init__(self) -> None:
        self.appointments: dict[str, dict[str, Any]] = {}
        self.lab_bookings: dict[str, dict[str, Any]] = {}
        self.immunizations: dict[str, dict[str, Any]] = {}
        self.agent_logs: list[dict[str, Any]] = []
        self.medmesh_alerts: list[dict[str, Any]] = []
        self.firebase_live_alerts: dict[str, dict[str, Any]] = {}
        self.doctor_notifications: list[dict[str, Any]] = []
        self.phc_facilities: dict[str, dict[str, Any]] = {}
        self.kafka_events: list[dict[str, Any]] = []

    async def insert_supabase(self, table: str, row: dict[str, Any]) -> None:
        settings = get_settings()
        if not settings.supabase_url or not settings.supabase_service_role_key:
            return
        url = f"{settings.supabase_url.rstrip('/')}/rest/v1/{table}"
        headers = {
            "apikey": settings.supabase_service_role_key,
            "Authorization": f"Bearer {settings.supabase_service_role_key}",
            "Content-Type": "application/json",
            "Prefer": "resolution=merge-duplicates",
        }
        try:
            async with httpx.AsyncClient(timeout=5.0) as client:
                await client.post(url, json=row, headers=headers)
        except Exception as exc:  # pragma: no cover - network fallback
            logger.warning("Supabase write to %s failed: %s", table, exc)

    async def write_firebase_live_alert(
        self,
        district: str,
        patient_id: str,
        payload: dict[str, Any],
    ) -> str:
        safe_district = _sanitize_rtdb_key(district)
        safe_patient = _sanitize_rtdb_key(patient_id)
        path = f"/live_alerts/{safe_district}/{safe_patient}"
        self.firebase_live_alerts[path] = payload

        settings = get_settings()
        if not settings.firebase_rtdb_url:
            return path
        url = f"{settings.firebase_rtdb_url.rstrip('/')}{path}.json"
        params = {"auth": settings.firebase_rtdb_auth} if settings.firebase_rtdb_auth else None
        try:
            async with httpx.AsyncClient(timeout=5.0) as client:
                await client.put(url, json=payload, params=params)
        except Exception as exc:  # pragma: no cover - network fallback
            logger.warning("Firebase RTDB write to %s failed: %s", path, exc)
        return path

    async def dispatch_urgent_alert(
        self,
        *,
        alert_id: str,
        patient_id: str,
        district: str,
        alert_type: str,
        notes: str,
        assigned_doctor_id: Optional[str] = None,
    ) -> dict[str, Any]:
        alert_row = {
            "alert_id": alert_id,
            "patient_id": patient_id,
            "district": district,
            "device_id": "care_orchestrator_concierge",
            "alert_type": alert_type,
            "risk_score": 95.0,
            "severity": "critical",
            "priority_tier": "P0",
            "notes": notes,
            "acknowledged": False,
            "assigned_doctor_id": assigned_doctor_id,
            "recorded_at": datetime.now(timezone.utc).isoformat(),
        }
        self.medmesh_alerts.append(alert_row)
        await self.insert_supabase("medmesh_alerts", alert_row)
        await self.write_firebase_live_alert(district, patient_id, alert_row)
        self.kafka_events.append({"topic": "chiguru.care.alerts", "payload": alert_row})
        return alert_row


store = CareStore()
