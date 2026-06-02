"""App-level smoke tests (no DB required — /health degrades gracefully)."""
from __future__ import annotations

from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_health_returns_200_and_request_id():
    r = client.get("/api/v1/health")
    assert r.status_code == 200
    assert r.json()["status"] in {"ok", "degraded"}
    assert "X-Request-ID" in r.headers


def test_protected_route_requires_token():
    # change-password with no Authorization header → 401 envelope
    r = client.post("/api/v1/auth/change-password", json={"old_password": "x", "new_password": "xxxxxxxx"})
    assert r.status_code == 401
    assert r.json()["error"]["code"] == "INVALID_TOKEN"


def test_openapi_exposes_auth_routes():
    paths = client.get("/openapi.json").json()["paths"]
    for p in ("/api/v1/auth/login", "/api/v1/auth/refresh", "/api/v1/auth/logout"):
        assert p in paths
