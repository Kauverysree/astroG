# 05_BACKEND.md — FastAPI architecture & rules

> How the backend is layered, secured and made fast. Linked by every backend module. Stack:
> [`03_TECHNOLOGY.md`](03_TECHNOLOGY.md). Schema: [`04_DATABASE.md`](04_DATABASE.md).
> Contracts: [`07_API.md`](07_API.md). Security: [`08_VULNERABILITY.md`](08_VULNERABILITY.md).

## 1. Layout (modular monolith, microservice-ready)
```
src/backend/app/
  main.py                 # app factory, router include, middleware, lifespan (db/redis)
  core/                   # config(pydantic-settings), security(jwt,bcrypt), redis, logging, tz
  db/                     # session(async), base, tenant filter dependency
  models/                 # SQLAlchemy models (1:1 with 04_DATABASE.md)
  schemas/                # Pydantic v2 request/response (per module)
  services/               # business logic (the ONLY place that writes DB + emits audit)
  api/v1/                 # routers (per module) — thin: validate→call service→shape response
  middleware/             # rbac, tenant_guard, rate_limit, request_id, error_handler
  tests/
```
**Discipline:** routers are thin; **all writes go through `services/`**; services call the audit
hook. No business logic in routers, no DB in routers.

## 2. Request lifecycle (every protected endpoint)
```
HTTP → request_id mw → rate_limit (slowapi) → JWT verify (RS256, jti not blacklisted)
     → resolve current_user + tenant_id → require_role(...) → router
     → service (tenant-scoped query) → audit hook on CUD → Pydantic response
```
Three FastAPI dependencies do the gatekeeping:
- `get_current_user` — decode JWT, load user, check `token_blacklist`.
- `require_tenant` — inject `tenant_id`; **every service query must use it**.
- `require_role("astrologer", ...)` — 403 if role not in allowed set ([`07_API.md`](07_API.md)).

## 3. Auth (see [`01_AUTHENTICATION`](../modules/01_AUTHENTICATION/SPEC.md))
- JWT **RS256**, access 15 min / refresh 7 days, **rotation** (old refresh → blacklist).
- Claims: `sub`(user_id), `tenant_id`, `role`, `jti`, `exp`. Verify `jti` not blacklisted.
- Passwords: **bcrypt** via passlib. Min 8 chars. Change-password logs out other sessions.
- Sessions tracked in `login_sessions` (device_info, ip) for device management.

## 4. Tenant isolation (the most important rule)
- A single dependency yields `tenant_id` from the JWT — **never** from request body/query.
- Base repository method `scoped(query)` injects `.where(Model.tenant_id == tenant_id)`.
- `master_admin` endpoints are the **only** cross-tenant queries; they live under `/admin/*`
  and require `role=master_admin`. Everything else is tenant-bound.

## 5. Audit hook (cross-cutting — [`13_AUDIT`](../modules/13_AUDIT/SPEC.md))
`services.audit.record(action_type, entity_type, entity_id, prev, new, request)` is called
**inside the service** after every CREATE/UPDATE/DELETE and on LOGIN/LOGOUT. Stores JSONB diff,
`ip_address`, `device_info`. Called in the service layer, **not** the API handler.

## 6. Errors & responses
- Uniform envelope: `{ "error": { "code", "message", "details" } }` with proper HTTP status.
- Status map: 400 validation · 401 auth · 402 subscription expired · 403 role/tenant · 404 ·
  409 duplicate (e.g. customer mobile) · 422 Pydantic · 429 rate limit. Catalogue:
  [`09_ERROR_DEBUG.md`](09_ERROR_DEBUG.md).
- Global exception handler converts unhandled errors to 500 with a request_id (no stack leak).

## 7. Performance budget (< 500 ms common ops)
- Async everywhere (asyncpg, async SQLAlchemy).
- **Redis caches:** dashboard summary (5 min), services/master (1 h), subscription status (1 h),
  customer search (1 min), calendar month (invalidate on appointment CUD).
- Indexes per [`04_DATABASE.md`](04_DATABASE.md). Dashboard = **one** aggregate call.
- Pagination on all list endpoints (`page`, `page_size`, default 20).

## 8. Subscription enforcement middleware ([`15_SUBSCRIPTION`](../modules/15_SUBSCRIPTION/SPEC.md))
On every tenant request: check cached sub status. If `expired` and past **3-day grace** → `402
Payment Required`. Auth + subscription endpoints are exempt.

## 9. Backend definition of done
Routers thin · services own writes + audit · tenant filter on every query · roles enforced ·
Pydantic on all I/O · indexes present · `pytest` green · `/health` 200 ·
security checklist passed.
