"""Auth router — 07_API.md #1-4. Thin: validate → service → response."""
from __future__ import annotations

from fastapi import APIRouter, Depends, Header, Request
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.ratelimit import limiter
from app.core.security import decode_token
from app.db.deps import CurrentUser, get_current_user
from app.db.session import get_db
from app.schemas.auth import (
    AccessResponse,
    ChangePasswordRequest,
    LoginRequest,
    RefreshRequest,
    TokenResponse,
)
from app.services import auth as svc

router = APIRouter(prefix="/auth", tags=["auth"])


def _client_ip(request: Request) -> str | None:
    return request.client.host if request.client else None


@router.post("/login", response_model=TokenResponse)
@limiter.limit("5/minute")
async def login(request: Request, body: LoginRequest, db: AsyncSession = Depends(get_db)):
    return await svc.login(
        db, mobile=body.mobile_number, password=body.password,
        ip=_client_ip(request), device=body.device_info,
    )


@router.post("/refresh", response_model=AccessResponse)
@limiter.limit("20/minute")
async def refresh(request: Request, body: RefreshRequest, db: AsyncSession = Depends(get_db)):
    return await svc.refresh(db, refresh_token=body.refresh_token)


@router.post("/logout", status_code=200)
async def logout(
    body: RefreshRequest | None = None,
    authorization: str = Header(default=""),
    user: CurrentUser = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    access_claims = decode_token(authorization.split(" ", 1)[1].strip())
    await svc.logout(
        db, access_claims=access_claims,
        refresh_token=body.refresh_token if body else None, user_id=user.id,
    )
    return {"ok": True}


@router.post("/change-password", status_code=200)
async def change_password(
    body: ChangePasswordRequest,
    user: CurrentUser = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    await svc.change_password(db, user_id=user.id, old=body.old_password, new=body.new_password)
    return {"ok": True}
