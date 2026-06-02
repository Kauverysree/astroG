"""FastAPI app factory — middleware, routers, error handlers (05_BACKEND.md §1)."""
from __future__ import annotations

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from slowapi import _rate_limit_exceeded_handler
from slowapi.errors import RateLimitExceeded

from app.api.v1 import api_router
from app.core.config import settings
from app.core.errors import install_error_handlers
from app.core.ratelimit import limiter
from app.middleware import RequestContextMiddleware


def create_app() -> FastAPI:
    app = FastAPI(
        title="ASTRO-G API",
        version="0.1.0",
        description="Multi-tenant SaaS booking + CRM for astrologers.",
    )

    app.state.limiter = limiter
    app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)

    app.add_middleware(RequestContextMiddleware)
    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_list or ["*"],
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    install_error_handlers(app)
    app.include_router(api_router, prefix="/api/v1")
    return app


app = create_app()
