"""Unit tests for auth primitives — run without a database (JWT + bcrypt)."""
from __future__ import annotations

import pytest
from jose import JWTError

from app.core.security import (
    create_access_token,
    create_refresh_token,
    decode_token,
    hash_password,
    verify_password,
)


def test_password_hash_roundtrip():
    h = hash_password("astro@123")
    assert h != "astro@123"
    assert verify_password("astro@123", h)
    assert not verify_password("wrong", h)


def test_access_token_claims():
    tok = create_access_token(user_id="u1", tenant_id="t1", role="astrologer")
    claims = decode_token(tok)
    assert claims["sub"] == "u1"
    assert claims["tenant_id"] == "t1"
    assert claims["role"] == "astrologer"
    assert claims["type"] == "access"
    assert "jti" in claims and "exp" in claims


def test_refresh_token_type_and_unique_jti():
    a = decode_token(create_refresh_token(user_id="u1", tenant_id="t1", role="astrologer"))
    b = decode_token(create_refresh_token(user_id="u1", tenant_id="t1", role="astrologer"))
    assert a["type"] == "refresh"
    assert a["jti"] != b["jti"]  # rotation relies on unique jti


def test_tampered_token_rejected():
    tok = create_access_token(user_id="u1", tenant_id="t1", role="astrologer")
    with pytest.raises(JWTError):
        decode_token(tok + "x")
