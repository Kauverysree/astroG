"""Auth service — login, refresh (rotation), logout, change-password. Module 01 SPEC."""
from __future__ import annotations

import hashlib
from datetime import datetime, timezone

from fastapi import HTTPException, status
from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.security import (
    JWTError,
    create_access_token,
    create_refresh_token,
    decode_token,
    hash_password,
    verify_password,
)
from app.models import LoginSession, TokenBlacklist, User
from app.services import audit


def _bad_credentials() -> HTTPException:
    return HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail={"error": {"code": "BAD_CREDENTIALS", "message": "Invalid mobile or password"}},
    )


def _sha(value: str) -> str:
    return hashlib.sha256(value.encode()).hexdigest()


async def _blacklist(db: AsyncSession, claims: dict) -> None:
    jti = claims.get("jti")
    if not jti:
        return
    exists = await db.scalar(select(TokenBlacklist.id).where(TokenBlacklist.token_jti == jti))
    if exists:
        return
    exp = claims.get("exp")
    expires_at = datetime.fromtimestamp(exp, tz=timezone.utc) if exp else None
    db.add(TokenBlacklist(token_jti=jti, user_id=claims.get("sub"), expires_at=expires_at))


async def login(
    db: AsyncSession, *, mobile: str, password: str, ip: str | None, device: dict | None
):
    user = await db.scalar(
        select(User).where(User.mobile_number == mobile, User.is_active.is_(True)).limit(1)
    )
    if user is None or not verify_password(password, user.password_hash):
        raise _bad_credentials()

    tenant_id = str(user.tenant_id) if user.tenant_id else None
    access = create_access_token(user_id=str(user.id), tenant_id=tenant_id, role=user.role)
    refresh = create_refresh_token(user_id=str(user.id), tenant_id=tenant_id, role=user.role)

    db.add(
        LoginSession(
            user_id=user.id,
            tenant_id=user.tenant_id,
            device_info=device,
            ip_address=ip,
            refresh_token_hash=_sha(refresh),
            expires_at=datetime.fromtimestamp(decode_token(refresh)["exp"], tz=timezone.utc),
        )
    )
    user.last_login = datetime.now(timezone.utc)
    await audit.record(
        db, action_type="LOGIN", entity_type="user", entity_id=user.id,
        tenant_id=user.tenant_id, user_id=user.id, ip_address=ip, device_info=device,
    )
    await db.commit()
    return {
        "access_token": access,
        "refresh_token": refresh,
        "user_role": user.role,
        "tenant_id": tenant_id,
        "language_pref": user.language_pref,
    }


async def refresh(db: AsyncSession, *, refresh_token: str):
    try:
        claims = decode_token(refresh_token)
    except JWTError:
        raise _bad_credentials() from None
    if claims.get("type") != "refresh":
        raise _bad_credentials()
    jti = claims.get("jti")
    if await db.scalar(select(TokenBlacklist.id).where(TokenBlacklist.token_jti == jti)):
        raise _bad_credentials()

    await _blacklist(db, claims)  # rotation: old refresh can't be reused
    access = create_access_token(
        user_id=claims["sub"], tenant_id=claims.get("tenant_id"), role=claims["role"]
    )
    new_refresh = create_refresh_token(
        user_id=claims["sub"], tenant_id=claims.get("tenant_id"), role=claims["role"]
    )
    await db.commit()
    return {"access_token": access, "refresh_token": new_refresh}


async def logout(db: AsyncSession, *, access_claims: dict, refresh_token: str | None, user_id: str):
    await _blacklist(db, access_claims)
    if refresh_token:
        try:
            await _blacklist(db, decode_token(refresh_token))
        except JWTError:
            pass
    await db.execute(
        update(LoginSession).where(LoginSession.user_id == user_id).values(is_active=False)
    )
    await audit.record(db, action_type="LOGOUT", entity_type="user", entity_id=user_id, user_id=user_id)
    await db.commit()


async def change_password(db: AsyncSession, *, user_id: str, old: str, new: str):
    user = await db.get(User, user_id)
    if user is None or not verify_password(old, user.password_hash):
        raise _bad_credentials()
    user.password_hash = hash_password(new)
    # logout all other sessions (refresh tokens become unusable)
    await db.execute(
        update(LoginSession).where(LoginSession.user_id == user_id).values(is_active=False)
    )
    await audit.record(
        db, action_type="UPDATE", entity_type="user", entity_id=user.id,
        tenant_id=user.tenant_id, user_id=user.id, new_value={"password_changed": True},
    )
    await db.commit()
