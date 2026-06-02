"""Rate limiting via slowapi (Redis-backed in prod, in-memory in dev).

Login 5/min/IP, general 100/min/user — see 05_BACKEND.md §2 / module 01 SPEC.
"""
from __future__ import annotations

from slowapi import Limiter
from slowapi.util import get_remote_address

from app.core.config import settings

# storage_uri uses Redis when available; falls back to memory:// for local dev/tests.
_storage = settings.redis_url if settings.redis_url else "memory://"
limiter = Limiter(key_func=get_remote_address, storage_uri=_storage, default_limits=[])
