"""FastAPI entrypoint for the Chiguru Care Orchestrator microservice."""

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.config import get_settings

settings = get_settings()

app = FastAPI(
    title="Chiguru Care Orchestrator API",
    description=(
        "Multi-Agent Maternal Specialist Concierge, Clinical Bookings, "
        "Immunization/Welfare Sync & Regional Malnad PHC Stockout/Heatmap Microservice."
    ),
    version="0.1.0",
    docs_url="/docs",
    redoc_url="/redoc",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/health", tags=["health"])
async def health_check() -> dict[str, str]:
    return {
        "status": "ok",
        "service": settings.service_name,
        "environment": settings.environment,
    }
