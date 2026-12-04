"""LangGraph state-machine router for the Maternal Specialist Concierge."""

from __future__ import annotations

import uuid
from datetime import datetime, timezone
from typing import Optional, TypedDict

from langgraph.graph import END, StateGraph

from app.agents.guardrails import (
    append_disclaimer,
    detect_red_flags,
    get_emergency_message,
    has_severe_distress,
)
from app.agents.specialists import SPECIALIST_HANDLERS
from app.clients import store
from app.schemas import AgentPersona, SpecialistAgentMessageOut, SpecialistChatRequest


class ConciergeState(TypedDict, total=False):
    patient_id: str
    session_id: str
    user_query: str
    language: str
    agent_persona: Optional[str]
    gestational_week: int
    active_conditions: list[str]
    district: str
    assigned_doctor_id: Optional[str]
    red_flags: list[str]
    safety_guardrail_triggered: bool
    escalated_to_doctor: bool
    draft_response: str
    final_response: str


def _infer_persona(query: str, requested: Optional[str]) -> AgentPersona:
    if requested in SPECIALIST_HANDLERS:
        return requested  # type: ignore[return-value]
    q = query.lower()
    if any(k in q for k in ("yoga", "stretch", "pranayama", "breathing", "ಯೋಗ", "योग")):
        return "prenatal_yoga"
    if any(k in q for k in ("food", "diet", "nutrition", "ragi", "moringa", "iron", "gdm", "dipsi", "ಆಹಾರ", "ರಾಗಿ", "पोषण")):
        return "nutrition_chiguru"
    if any(k in q for k in ("stress", "sad", "depress", "sleep", "mood", "epds", "anxiety", "ಒತ್ತಡ", "ಮನಸ್ಸು", "तनाव")):
        return "mental_health_epds"
    if any(k in q for k in ("thayi", "pmmvy", "jsy", "108", "nagu", "scheme", "welfare", "ಯೋಜನೆ", "योजना")):
        return "welfare_schemes"
    if any(k in q for k in ("breastfeed", "latch", "milk", "lochia", "wound", "postpartum", "ಸ್ತನ್ಯಪಾನ", "स्तनपान")):
        return "lactation_postpartum"
    return "medication_explainer"


def pre_guardrail_node(state: ConciergeState) -> ConciergeState:
    query = state.get("user_query", "")
    flags = detect_red_flags(query)
    persona = _infer_persona(query, state.get("agent_persona"))
    severe_distress = persona == "mental_health_epds" and has_severe_distress(query)
    if severe_distress and "severe_mental_distress" not in flags:
        flags.append("severe_mental_distress")

    triggered = len(flags) > 0
    return {
        "agent_persona": persona,
        "red_flags": flags,
        "safety_guardrail_triggered": triggered,
        "escalated_to_doctor": triggered,
    }


def route_after_pre_guardrail(state: ConciergeState) -> str:
    if state.get("safety_guardrail_triggered"):
        return "emergency_escalation"
    return "specialist"


def emergency_escalation_node(state: ConciergeState) -> ConciergeState:
    lang = state.get("language", "en")
    flags = state.get("red_flags", [])
    return {"draft_response": get_emergency_message(lang, flags)}


def specialist_node(state: ConciergeState) -> ConciergeState:
    persona = state.get("agent_persona") or "medication_explainer"
    handler = SPECIALIST_HANDLERS.get(persona, SPECIALIST_HANDLERS["medication_explainer"])
    response = handler(
        query=state.get("user_query", ""),
        language=state.get("language", "en"),
        gestational_week=state.get("gestational_week", 20),
        active_conditions=state.get("active_conditions", []),
    )
    return {"draft_response": response}


def post_guardrail_node(state: ConciergeState) -> ConciergeState:
    draft = state.get("draft_response", "")
    lang = state.get("language", "en")
    post_flags = detect_red_flags(draft)
    triggered = bool(state.get("safety_guardrail_triggered"))
    escalated = bool(state.get("escalated_to_doctor"))

    if post_flags and not triggered:
        triggered = True
        escalated = True
        draft = get_emergency_message(lang, post_flags)

    return {
        "safety_guardrail_triggered": triggered,
        "escalated_to_doctor": escalated,
        "final_response": append_disclaimer(draft, lang),
    }


def _build_graph():
    builder = StateGraph(ConciergeState)
    builder.add_node("pre_guardrail", pre_guardrail_node)
    builder.add_node("emergency_escalation", emergency_escalation_node)
    builder.add_node("specialist", specialist_node)
    builder.add_node("post_guardrail", post_guardrail_node)

    builder.set_entry_point("pre_guardrail")
    builder.add_conditional_edges(
        "pre_guardrail",
        route_after_pre_guardrail,
        {
            "emergency_escalation": "emergency_escalation",
            "specialist": "specialist",
        },
    )
    builder.add_edge("emergency_escalation", "post_guardrail")
    builder.add_edge("specialist", "post_guardrail")
    builder.add_edge("post_guardrail", END)
    return builder.compile()


concierge_graph = _build_graph()


async def run_specialist_concierge(
    req: SpecialistChatRequest,
) -> SpecialistAgentMessageOut:
    result = concierge_graph.invoke(
        {
            "patient_id": req.patient_id,
            "session_id": req.session_id,
            "user_query": req.user_query,
            "language": req.language,
            "agent_persona": req.agent_persona,
            "gestational_week": req.gestational_week,
            "active_conditions": req.active_conditions,
            "district": req.district,
            "assigned_doctor_id": req.assigned_doctor_id,
        }
    )

    msg_id = f"msg_{uuid.uuid4().hex[:12]}"
    created_at = datetime.now(timezone.utc)
    persona: AgentPersona = result["agent_persona"]  # type: ignore[assignment]
    triggered = bool(result.get("safety_guardrail_triggered"))
    escalated = bool(result.get("escalated_to_doctor"))

    if escalated:
        await store.dispatch_urgent_alert(
            alert_id=f"alert_{uuid.uuid4().hex[:12]}",
            patient_id=req.patient_id,
            district=req.district,
            alert_type="concierge_red_flag_p0",
            notes=f"Concierge guardrail triggered ({', '.join(result.get('red_flags', []))}): {req.user_query[:200]}",
            assigned_doctor_id=req.assigned_doctor_id,
        )

    out = SpecialistAgentMessageOut(
        id=msg_id,
        patient_id=req.patient_id,
        session_id=req.session_id,
        agent_persona=persona,
        language=req.language,
        user_query=req.user_query,
        agent_response=result["final_response"],
        safety_guardrail_triggered=triggered,
        escalated_to_doctor=escalated,
        created_at=created_at,
    )
    row = out.model_dump(mode="json")
    store.agent_logs.append(row)
    await store.insert_supabase("specialist_agent_logs", row)
    return out
