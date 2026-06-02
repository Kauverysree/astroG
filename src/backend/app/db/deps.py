"""Auth/tenant/role dependencies — the gatekeeping layer (05_BACKEND.md §2-4)."""
from __future__ import annotations

from dataclasses import dataclass

from fastapi import Depends, Header, HTTPException, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.security import JWTError, decode_token
from app.db.session import get_db
from app.models import TokenBlacklist, User

_CREDS_EXC = HTTPException(
    status_code=status.HTTP_401_UNAUTHORIZED,
    detail={"error": {"code": "INVALID_TOKEN", "message": "Could not validate credentials"}},
    headers={"WWW-Authenticate": "Bearer"},
)


@dataclass
class CurrentUser:
    id: str
    tenant_id: str | None
    role: str
    jti: str


async def get_current_user(
    authorization: str = Header(default=""),
    db: AsyncSession = Depends(get_db),
) -> CurrentUser:
    if not authorization.lower().startswith("bearer "):
        raise _CREDS_EXC
    token = authorization.split(" ", 1)[1].strip()
    try:
        claims = decode_token(token)
    except JWTError as exc:  # noqa: F841
        raise _CREDS_EXC from None
    if claims.get("type") != "access":
        raise _CREDS_EXC
    jti = claims.get("jti", "")
    # Blacklist check (rotation/logout)
    blacklisted = await db.scalar(select(TokenBlacklist.id).where(TokenBlacklist.token_jti == jti))
    if blacklisted:
        raise _CREDS_EXC
    # Confirm user still active
    user = await db.get(User, claims.get("sub"))
    if user is None or not user.is_active:
        raise _CREDS_EXC
    return CurrentUser(id=str(user.id), tenant_id=claims.get("tenant_id"), role=user.role, jti=jti)


async def require_tenant(user: CurrentUser = Depends(get_current_user)) -> str:
    """Tenant id ALWAYS comes from the JWT, never the request body/query (05_BACKEND.md §4)."""
    if not user.tenant_id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail={"error": {"code": "NO_TENANT", "message": "Tenant context required"}},
        )
    return user.tenant_id


def require_role(*roles: str):
    async def _dep(user: CurrentUser = Depends(get_current_user)) -> CurrentUser:
        if user.role not in roles:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail={"error": {"code": "FORBIDDEN", "message": "Insufficient role"}},
            )
        return user

    return _dep
