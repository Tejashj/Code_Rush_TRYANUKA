from __future__ import annotations

import os
from dataclasses import dataclass
from pathlib import Path


@dataclass(frozen=True)
class Settings:
    service_name: str = "chiguru-ai-gateway-ops"
    groq_api_key: str = os.getenv("GROQ_API_KEY", "")
    gemini_api_key: str = os.getenv("GEMINI_API_KEY", "")
    ollama_base_url: str = os.getenv("OLLAMA_BASE_URL", "")
    gateway_timeout_sec: float = float(os.getenv("GATEWAY_TIMEOUT_SEC", "8.0"))

    qdrant_url: str = os.getenv("QDRANT_URL", "")
    qdrant_api_key: str = os.getenv("QDRANT_API_KEY", "")
    qdrant_collection: str = os.getenv("QDRANT_COLLECTION", "chiguru_clinical_guidelines")

    langfuse_public_key: str = os.getenv("LANGFUSE_PUBLIC_KEY", "")
    langfuse_secret_key: str = os.getenv("LANGFUSE_SECRET_KEY", "")
    langfuse_host: str = os.getenv("LANGFUSE_HOST", "https://cloud.langfuse.com")

    trace_log_path: Path = Path(
        os.getenv(
            "TRACE_LOG_PATH",
            str(Path(__file__).resolve().parent.parent / "traces" / "clinical_llmops.jsonl"),
        )
    )


def get_settings() -> Settings:
    return Settings()
