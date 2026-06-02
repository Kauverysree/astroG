"""Security primitives: bcrypt password hashing + JWT RS256 sign/verify.

See docs/project/05_BACKEND.md §3 and docs/project/03_TECHNOLOGY.md (auth tokens / hashing).
Keys are loaded from PEM paths; if absent in dev, an ephemeral RSA keypair is generated so the
app runs out-of-the-box. Generate persistent keys with scripts/gen_jwt_keys.py.
"""
from __future__ import annotations

import uuid
from datetime import datetime, timedelta, timezone
from functools import lru_cache
from pathlib import Path

from jose import JWTError, jwt
from passlib.context import CryptContext

from app.core.config import settings

ALGORITHM = "RS256"
_pwd = CryptContext(schemes=["bcrypt"], deprecated="auto")


# ---- passwords ----------------------------------------------------------------
def hash_password(raw: str) -> str:
    return _pwd.hash(raw)


def verify_password(raw: str, hashed: str) -> bool:
    return _pwd.verify(raw, hashed)


# ---- RSA keypair (load or generate) -------------------------------------------
@lru_cache
def _keys() -> tuple[str, str]:
    priv_path = Path(settings.jwt_private_key_path)
    pub_path = Path(settings.jwt_public_key_path)
    if priv_path.exists() and pub_path.exists():
        return priv_path.read_text(), pub_path.read_text()
    # Ephemeral dev keypair
    from cryptography.hazmat.primitives import serialization
    from cryptography.hazmat.primitives.asymmetric import rsa

    key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
    priv_pem = key.private_bytes(
        serialization.Encoding.PEM,
        serialization.PrivateFormat.PKCS8,
        serialization.NoEncryption(),
    ).decode()
    pub_pem = (
        key.public_key()
        .public_bytes(serialization.Encoding.PEM, serialization.PublicFormat.SubjectPublicKeyInfo)
        .decode()
    )
    return priv_pem, pub_pem


def _now() -> datetime:
    return datetime.now(timezone.utc)


def _encode(claims: dict, expires_delta: timedelta) -> str:
    priv, _ = _keys()
    payload = {**claims, "iat": _now(), "exp": _now() + expires_delta, "jti": uuid.uuid4().hex}
    return jwt.encode(payload, priv, algorithm=ALGORITHM)


def create_access_token(*, user_id: str, tenant_id: str | None, role: str) -> str:
    return _encode(
        {"sub": user_id, "tenant_id": tenant_id, "role": role, "type": "access"},
        timedelta(minutes=settings.access_token_min),
    )


def create_refresh_token(*, user_id: str, tenant_id: str | None, role: str) -> str:
    return _encode(
        {"sub": user_id, "tenant_id": tenant_id, "role": role, "type": "refresh"},
        timedelta(days=settings.refresh_token_days),
    )


def decode_token(token: str) -> dict:
    """Decode + verify a JWT. Raises JWTError on any failure."""
    _, pub = _keys()
    return jwt.decode(token, pub, algorithms=[ALGORITHM])


__all__ = [
    "JWTError",
    "hash_password",
    "verify_password",
    "create_access_token",
    "create_refresh_token",
    "decode_token",
]
