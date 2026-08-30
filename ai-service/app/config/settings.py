"""Application settings loaded from environment."""

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    app_name: str = "ai-service"
    debug: bool = False
    redis_url: str = "redis://localhost:6379/1"
    rag_database_url: str = ""
    rails_api_url: str = "http://localhost:3000"
    anthropic_api_key: str = ""
    openai_api_key: str = ""
    llm_provider: str = "anthropic"
    ollama_base_url: str = "http://host.docker.internal:11434"
    ollama_model: str = "llama3.2"
    embedding_dimensions: int = 1536
    chunk_size: int = 512
    chunk_overlap: int = 64


settings = Settings()
