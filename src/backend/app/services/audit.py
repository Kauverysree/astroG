"""Audit hook — called inside services after every CUD and on LOGIN/LOGOUT (05_BACKEND.md §5)."""
from __future__ import annotations

from sqlalchemy.ext.asyncio import AsyncSession

from app.models import AuditLog


async def record(
    db: AsyncSession,
    *,
    action_type: str,
    entity_type: str | None = None,
    entity_id=None,
    tenant_id=None,
    user_id=None,
    previous_value: dict | None = None,
    new_value: dict | None = None,
    ip_address: str | None = None,
    device_info: dict | None = None,
) -> None:
    db.add(
        AuditLog(
            action_type=action_type,
            entity_type=entity_type,
            entity_id=entity_id,
            tenant_id=tenant_id,
            user_id=user_id,
            previous_value=previous_value,
            new_value=new_value,
            ip_address=ip_address,
            device_info=device_info,
        )
    )
    # flush so the row participates in the caller's transaction; caller commits.
    await db.flush()
