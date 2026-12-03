"""Pytest fixtures for Care Orchestrator unit and integration tests."""

import sys
from pathlib import Path
import pytest

SERVICE_ROOT = Path(__file__).resolve().parents[1]
if str(SERVICE_ROOT) not in sys.path:
    sys.path.insert(0, str(SERVICE_ROOT))

from app.clients import store  # noqa: E402


@pytest.fixture(autouse=True)
def reset_in_memory_store():
    store.appointments.clear()
    store.lab_bookings.clear()
    store.immunizations.clear()
    store.agent_logs.clear()
    store.medmesh_alerts.clear()
    store.firebase_live_alerts.clear()
    store.doctor_notifications.clear()
    store.phc_facilities.clear()
    store.kafka_events.clear()
    yield
