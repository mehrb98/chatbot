"""LLM provider factory."""

from langchain_anthropic import ChatAnthropic
from langchain_openai import ChatOpenAI

from app.config.settings import settings


def get_chat_model():
    if settings.llm_provider == "ollama":
        return ChatOpenAI(
            model=settings.ollama_model,
            api_key="ollama",
            base_url=f"{settings.ollama_base_url.rstrip('/')}/v1",
            streaming=True,
        )

    if settings.llm_provider == "openai" and settings.openai_api_key:
        return ChatOpenAI(
            model="gpt-4o-mini",
            api_key=settings.openai_api_key,
            streaming=True,
        )

    if settings.llm_provider == "anthropic" and settings.anthropic_api_key:
        return ChatAnthropic(
            model="claude-3-5-haiku-latest",
            api_key=settings.anthropic_api_key,
            streaming=True,
        )

    if settings.openai_api_key:
        return ChatOpenAI(
            model="gpt-4o-mini",
            api_key=settings.openai_api_key,
            streaming=True,
        )

    if settings.anthropic_api_key:
        return ChatAnthropic(
            model="claude-3-5-haiku-latest",
            api_key=settings.anthropic_api_key,
            streaming=True,
        )

    raise RuntimeError(
        "No LLM configured. Set LLM_PROVIDER=ollama (free, local), "
        "or provide ANTHROPIC_API_KEY / OPENAI_API_KEY."
    )
