# 03_TECHNOLOGY.md — Every technology + why (the rule: each capability names its tech)

> The owner asked: *"list all the technologies — e.g. if search box → Elastic."* This file is
> the **authoritative tech registry**. No library may be used unless it appears here. To add
> one, append a row with a one-line rationale, then code. Linked by every module SPEC.

## A. Capability → technology map (the "search→Elastic" table)
| Capability in the app          | Phase-1 technology                          | Future / scale                       |
|--------------------------------|---------------------------------------------|--------------------------------------|
| Global search box              | **PostgreSQL full-text (`tsvector`) + `pg_trgm`** fuzzy | **Elasticsearch** (search service) |
| Calendar (month/week/day)      | Flutter **table_calendar** + custom timeline painter | —                          |
| Charts (revenue/trends)        | Flutter **fl_chart**                        | —                                    |
| Caching (dashboard, search, sub status) | **Redis 7**                        | Redis cluster + read replicas        |
| WhatsApp messaging             | **Deep links** `wa.me/{mobile}?text=` via `url_launcher` | WhatsApp **Business API** workers |
| Payments capture (P1)          | Manual **Cash/UPI** tracking + UPI QR hint  | Online payment gateway               |
| Subscription billing           | **Razorpay** subscriptions + manual UPI upload | usage-metered billing             |
| Auth tokens                    | **JWT RS256** (access 15 m / refresh 7 d, rotation) | OAuth/SSO                    |
| Password hashing               | **bcrypt** (passlib)                        | argon2 option                        |
| Rate limiting                  | **slowapi** (Redis-backed)                  | gateway-level throttling             |
| Background jobs                 | none P1 (synchronous)                       | **Celery / queue** for reminders     |
| File/logo storage              | local static dir (≤2 MB, compressed)        | S3/object storage                    |
| Localisation (Tamil/English)   | **flutter_localizations + intl (ARB)**, Noto Sans Tamil | —                       |
| Animations                     | **flutter_animate** + **Lottie** (subtle)   | —                                    |
| Audit trail                    | Postgres **JSONB** diff, table partitioned by month | dedicated audit store        |
| Analytics aggregation          | Postgres `date_trunc` + composite indexes   | dedicated analytics service          |

## B. Frontend — Flutter
| Package                  | Role                                                  |
|--------------------------|-------------------------------------------------------|
| `flutter` 3.24+ / Dart 3 | app framework, Material 3                              |
| `flutter_riverpod`       | state management (providers, async) — chosen over Bloc for terseness |
| `go_router`              | declarative routing + **role guards** (astrologer/assistant/admin) |
| `dio`                    | HTTP client; interceptors for JWT, refresh-on-401, errors |
| `flutter_secure_storage` | store access/refresh tokens (Keystore-backed)         |
| `shared_preferences`     | onboarding-seen flag, theme, locale                   |
| `table_calendar`         | calendar grid (month/week)                            |
| `fl_chart`               | bar/line/pie charts (analytics, payments)             |
| `intl` + `flutter_localizations` | i18n, date/number formats (ta/en)             |
| `google_fonts`           | Noto Sans / **Noto Sans Tamil** (readability)         |
| `url_launcher`           | WhatsApp deep links, UPI intents                      |
| `image_picker` + `flutter_image_compress` | logo upload (compress ≤2 MB)         |
| `flutter_animate`        | micro-interactions, page transitions                  |
| `lottie`                 | splash + empty-state subtle motion                    |
| `freezed` + `json_serializable` | immutable models + JSON (de)serialisation      |
| `qr_flutter`             | UPI payment QR rendering                               |

## C. Backend — FastAPI / Python
| Package                  | Role                                                  |
|--------------------------|-------------------------------------------------------|
| `fastapi`                | REST API framework                                    |
| `uvicorn[standard]` + `gunicorn` | ASGI server (gunicorn workers in prod)        |
| `sqlalchemy` 2.0 (async) | ORM, parameterised queries (SQL-injection safe)       |
| `asyncpg`                | async PostgreSQL driver                               |
| `alembic`                | schema migrations                                     |
| `pydantic` v2 + `pydantic-settings` | request/response validation, env config    |
| `python-jose[cryptography]` | JWT RS256 sign/verify                              |
| `passlib[bcrypt]`        | password hashing                                      |
| `slowapi`                | rate limiting (login 5/min/IP; general 100/min/user)  |
| `redis` (async)          | cache, rate-limit store, sub-status cache             |
| `python-multipart`       | logo multipart upload                                 |
| `razorpay`               | subscription billing                                  |
| `structlog`              | structured JSON logging                               |
| `pytest` + `pytest-asyncio` + `httpx` | tests                                    |

## D. Database & infra
| Tech                | Role                                                       |
|---------------------|------------------------------------------------------------|
| **PostgreSQL 16**   | primary store; `gen_random_uuid()`, JSONB, `inet`, partitioning, `pg_trgm` |
| **Redis 7**         | cache + rate limit + sub status (TTLs per module)          |
| **Docker + compose**| local + deploy parity (db, redis, api, nginx)              |
| **Nginx**           | reverse proxy / TLS termination (prod)                     |
| **Asia/Kolkata**    | single timezone, all timestamps `TIMESTAMPTZ`              |

## E. Hard rules
1. **REST + JSON only** (no GraphQL P1).
2. **No raw SQL** — SQLAlchemy expressions only (injection defence).
3. **No Firebase** for core business logic (avoid lock-in; SRS recommendation).
4. **Every new dependency** → add a row above + note in [`12_CHANGELOG.md`](12_CHANGELOG.md).
5. Search starts on Postgres; the search service interface is abstracted so **Elasticsearch**
   can replace it without touching callers — see [`11_SEARCH`](../modules/11_SEARCH/SPEC.md).
