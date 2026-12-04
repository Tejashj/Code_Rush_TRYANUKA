"""Configuration settings for the Care Orchestrator microservice."""

from functools import lru_cache
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    service_name: str = "care_orchestrator"
    service_port: int = 8080
    environment: str = "development"

    supabase_url: str = ""
    supabase_service_role_key: str = ""

    firebase_rtdb_url: str = ""
    firebase_rtdb_auth: str = ""

    redis_url: str = "redis://localhost:6379/0"
    qdrant_url: str = "http://localhost:6333"
    qdrant_collection: str = "chiguru_maternal_guidelines"

    kafka_bootstrap_servers: str = ""
    kafka_care_topic: str = "chiguru.care.events"

    gemini_api_key: str = ""
    groq_api_key: str = ""
    ollama_base_url: str = "http://localhost:11434"

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )


@lru_cache
def get_settings() -> Settings:
    return Settings()
