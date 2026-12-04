"""Regional Chiguru PHC Stockout & Risk Heatmap Aggregator API."""

from __future__ import annotations

from datetime import datetime, timezone
from fastapi import APIRouter, WebSocket, WebSocketDisconnect

from app.clients import store
from app.schemas import PhcInventoryUpdate, PhcStockoutHeatmapEntryOut

router = APIRouter(prefix="/api/v1/operations", tags=["operations-heatmap"])

DEFAULT_CHIGURU_FACILITIES: list[dict] = [
    {
        "facility_id": "phc_thirthahalli",
        "facility_name": "Thirthahalli PHC",
        "taluk": "Thirthahalli",
        "latitude": 13.6886,
        "longitude": 75.2452,
        "active_high_risk_count": 5,
        "iron_folate_stock_status": "low",
        "oxytocin_stock_status": "adequate",
        "mgso4_stock_status": "adequate",
        "blood_units_available": 2,
    },
    {
        "facility_id": "fru_sagara",
        "facility_name": "Sagara FRU-CHC",
        "taluk": "Sagara",
        "latitude": 14.1670,
        "longitude": 75.0290,
        "active_high_risk_count": 8,
        "iron_folate_stock_status": "adequate",
        "oxytocin_stock_status": "low",
        "mgso4_stock_status": "adequate",
        "blood_units_available": 6,
    },
    {
        "facility_id": "phc_hosanagara",
        "facility_name": "Hosanagara PHC",
        "taluk": "Hosanagara",
        "latitude": 13.9167,
        "longitude": 75.0667,
        "active_high_risk_count": 4,
        "iron_folate_stock_status": "stockout",
        "oxytocin_stock_status": "adequate",
        "mgso4_stock_status": "low",
        "blood_units_available": 1,
    },
    {
        "facility_id": "phc_sringeri",
        "facility_name": "Sringeri PHC",
        "taluk": "Sringeri",
        "latitude": 13.4198,
        "longitude": 75.2567,
        "active_high_risk_count": 3,
        "iron_folate_stock_status": "adequate",
        "oxytocin_stock_status": "adequate",
        "mgso4_stock_status": "stockout",
        "blood_units_available": 0,
    },
    {
        "facility_id": "dh_mcgann_shivamogga",
        "facility_name": "McGann District Hospital",
        "taluk": "Shivamogga",
        "latitude": 13.9299,
        "longitude": 75.5681,
        "active_high_risk_count": 12,
        "iron_folate_stock_status": "adequate",
        "oxytocin_stock_status": "adequate",
        "mgso4_stock_status": "adequate",
        "blood_units_available": 18,
    },
]

_STOCK_PENALTY = {"adequate": 0.0, "low": 10.0, "stockout": 22.0}


def compute_composite_stress_score(
    *,
    active_high_risk_count: int,
    iron_folate_stock_status: str,
    oxytocin_stock_status: str,
    mgso4_stock_status: str,
    blood_units_available: int,
) -> float:
    """Compute 0-100 stress score combining P0/P1 load and critical stockouts."""
    load_score = min(40.0, active_high_risk_count * 4.0)
    drug_penalty = (
        _STOCK_PENALTY.get(iron_folate_stock_status, 0.0) * 0.7
        + _STOCK_PENALTY.get(oxytocin_stock_status, 0.0) * 1.0
        + _STOCK_PENALTY.get(mgso4_stock_status, 0.0) * 1.1
    )
    blood_penalty = 15.0 if blood_units_available == 0 else (7.0 if blood_units_available < 3 else 0.0)
    total = round(min(100.0, max(0.0, load_score + drug_penalty + blood_penalty)), 2)
    return total


def _ensure_seeded_facilities() -> None:
    if store.phc_facilities:
        return
    now_iso = datetime.now(timezone.utc).isoformat()
    for fac in DEFAULT_CHIGURU_FACILITIES:
        score = compute_composite_stress_score(
            active_high_risk_count=fac["active_high_risk_count"],
            iron_folate_stock_status=fac["iron_folate_stock_status"],
            oxytocin_stock_status=fac["oxytocin_stock_status"],
            mgso4_stock_status=fac["mgso4_stock_status"],
            blood_units_available=fac["blood_units_available"],
        )
        store.phc_facilities[fac["facility_id"]] = {
            **fac,
            "composite_stress_score": score,
            "updated_at": now_iso,
        }


@router.get("/phc-heatmap", response_model=list[PhcStockoutHeatmapEntryOut])
async def get_phc_heatmap() -> list[PhcStockoutHeatmapEntryOut]:
    """Return regional Chiguru PHC/FRU stockout & high-risk stress heatmap."""
    _ensure_seeded_facilities()
    ordered = sorted(
        store.phc_facilities.values(),
        key=lambda item: item["composite_stress_score"],
        reverse=True,
    )
    return [PhcStockoutHeatmapEntryOut(**row) for row in ordered]


@router.post("/phc-heatmap", response_model=PhcStockoutHeatmapEntryOut)
async def upsert_phc_inventory(
    payload: PhcInventoryUpdate,
) -> PhcStockoutHeatmapEntryOut:
    _ensure_seeded_facilities()
    score = compute_composite_stress_score(
        active_high_risk_count=payload.active_high_risk_count,
        iron_folate_stock_status=payload.iron_folate_stock_status,
        oxytocin_stock_status=payload.oxytocin_stock_status,
        mgso4_stock_status=payload.mgso4_stock_status,
        blood_units_available=payload.blood_units_available,
    )
    row = {
        **payload.model_dump(),
        "composite_stress_score": score,
        "updated_at": datetime.now(timezone.utc).isoformat(),
    }
    store.phc_facilities[payload.facility_id] = row
    await store.insert_supabase("phc_stockout_heatmap", row)
    return PhcStockoutHeatmapEntryOut(**row)


@router.websocket("/ws/phc-heatmap")
async def phc_heatmap_ws(websocket: WebSocket) -> None:
    await websocket.accept()
    try:
        _ensure_seeded_facilities()
        await websocket.send_json(list(store.phc_facilities.values()))
        while True:
            await websocket.receive_text()
            await websocket.send_json(list(store.phc_facilities.values()))
    except WebSocketDisconnect:
        return
