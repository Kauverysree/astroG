"""Auth request/response schemas (Pydantic v2). Contract: 07_API.md #1-4."""
from __future__ import annotations

from pydantic import BaseModel, Field


class LoginRequest(BaseModel):
    mobile_number: str = Field(min_length=4, max_length=15)
    password: str = Field(min_length=1, max_length=128)
    device_info: dict | None = None


class TokenResponse(BaseModel):
    access_token: str
    refresh_token: str
    user_role: str
    tenant_id: str | None
    language_pref: str
    token_type: str = "bearer"


class RefreshRequest(BaseModel):
    refresh_token: str


class AccessResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"


class ChangePasswordRequest(BaseModel):
    old_password: str = Field(min_length=1, max_length=128)
    new_password: str = Field(min_length=8, max_length=128)
