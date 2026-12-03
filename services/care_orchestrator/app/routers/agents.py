"""Multi-Agent Maternal Specialist Concierge API endpoints."""

from fastapi import APIRouter

from app.agents.graph import run_specialist_concierge
from app.clients import store
from app.schemas import SpecialistAgentMessageOut, SpecialistChatRequest

router = APIRouter(prefix="/api/v1/agents", tags=["specialist-concierge"])


@router.post("/chat", response_model=SpecialistAgentMessageOut)
async def chat_with_specialist(req: SpecialistChatRequest) -> SpecialistAgentMessageOut:
    """Route a maternal query through the LangGraph specialist concierge & clinical guardrails."""
    return await run_specialist_concierge(req)


@router.get("/sessions/{patient_id}", response_model=list[SpecialistAgentMessageOut])
async def get_patient_agent_logs(patient_id: str) -> list[SpecialistAgentMessageOut]:
    """Retrieve specialist concierge audit logs for a patient."""
    return [
        SpecialistAgentMessageOut(**row)
        for row in store.agent_logs
        if row.get("patient_id") == patient_id
    ]
