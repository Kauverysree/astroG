"""API v1 router aggregator. Modules register here as they are built."""
from __future__ import annotations

from fastapi import APIRouter

from app.api.v1 import auth, health

api_router = APIRouter()
api_router.include_router(health.router)
api_router.include_router(auth.router)
# Future modules: dashboard, appointments, customers, services, calendar, payments,
# expenses, whatsapp, analytics, search, announcements, audit, branding, assistants,
# subscription, admin — register here per docs/project/07_API.md.
