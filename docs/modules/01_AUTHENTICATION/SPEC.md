# Module 01 — Authentication & Security

> Full stack. Depends on: 00. Core: backend [`../../project/05_BACKEND.md`](../../project/05_BACKEND.md)
> · security [`../../project/08_VULNERABILITY.md`](../../project/08_VULNERABILITY.md) · schema
> [`../../project/04_DATABASE.md`](../../project/04_DATABASE.md) · API [`../../project/07_API.md`](../../project/07_API.md).
> This module establishes auth used by **every** other module.

## Screens (Flutter)
- **Login** — mobile + password, show/hide, remember-me, forgot link, large targets.
- **Forgot/Reset** — 3-step (mobile → OTP placeholder → reset); Phase-1 OTP is admin reset.
- **Change password** — old/new/confirm, min 8; on success force re-login + logout other sessions.
- **Role-based navigation** — after login route: astrologer → full, assistant → restricted,
  master_admin → admin panel (GoRouter guards).
- **Session management** — Dio interceptor: on 401 attempt refresh; fail → clear storage →
  Login with "Session expired".

## Endpoints ([`07_API.md`](../../project/07_API.md) #1–4)
`POST /auth/login` · `POST /auth/refresh` · `POST /auth/logout` · `POST /auth/change-password`.
- login → `{access(15m), refresh(7d), user_role, tenant_id, language_pref}`, store securely.
- refresh → new access; **rotate** refresh, blacklist old. logout → blacklist + clear session.

## Backend
- JWT **RS256**; claims `sub,tenant_id,role,jti,exp`. `get_current_user`/`require_tenant`/
  `require_role` dependencies. **RBAC middleware** validates token→tenant→role (403 else).
- **Rate limiting** (slowapi): login 5/min/IP, general 100/min/user → 429 + Retry-After.
- Security headers + Pydantic validation everywhere ([`08_VULNERABILITY.md`](../../project/08_VULNERABILITY.md)).

## DB ([`04_DATABASE.md`](../../project/04_DATABASE.md))
`users`, `login_sessions`, `token_blacklist`, `roles`/`permissions`/`role_permissions` (seed 3
roles). Cleanup job purges expired blacklist daily.

## Tech
`python-jose`, `passlib[bcrypt]`, `slowapi`, `redis`; Flutter `dio`, `flutter_secure_storage`,
`go_router`.

## Acceptance / checklists
- Token rotation works; 401→refresh→retry; assistant restrictions enforced server-side.
- Audit LOGIN/LOGOUT with ip/device ([`13_AUDIT`](../13_AUDIT/SPEC.md)).
- Security checklist ([`08 §8`](../../project/08_VULNERABILITY.md)) incl. **tenant-leak 404**; Testing
  ([`10 §4`](../../project/10_TESTING.md)) incl. authz 403 + rate 429.
