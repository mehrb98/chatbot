"""FastAPI application factory."""

from fastapi import FastAPI

from app.api.routes.chat import router as chat_router
from app.api.routes.health import router as health_router
from app.api.routes.rag import router as rag_router
from app.config.settings import settings


def create_app() -> FastAPI:
    app = FastAPI(title=settings.app_name, debug=settings.debug)
    app.include_router(health_router)
    app.include_router(chat_router, prefix="/agents")
    app.include_router(rag_router, prefix="/rag")
    return app


app = create_app()
