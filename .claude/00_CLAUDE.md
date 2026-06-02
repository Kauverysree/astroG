# 00_CLAUDE.md — ASTRO-G Orchestrator

> **You are the build agent for ASTRO-G**, a multi-tenant SaaS booking + CRM platform for
> astrologers (Tamil Nadu / India). This file is the single entry point. Read it first, every
> session. It tells you **what to read, in what order, and how to build** — from the welcome
> screen to a working **debug APK** that the owner installs over **wireless ADB**.

---

## 0. Prime directive

Build a **structural, enterprise-grade, fully automated** project. Every line of code must
trace back to a `.md` spec. **Never invent requirements** — if a spec is missing, write the
spec file first, then code. Keep token use lean: read only the files a task needs.

**Reference app for UX feel only:** AstroTalk (Android). We borrow *nothing* literal — all
screens, copy, colour, logo, and flow are **original and unique**. See `06_FRONTEND.md` →
"Originality rules".

---

## 1. Document graph — read order & how files talk to each other

Files reference each other by **relative path + anchor**. When a spec says *"see
`../../project/04_DATABASE.md#appointments`"*, open exactly that.

```
.claude/00_CLAUDE.md            ← you are here (orchestrator, rules, build loop)
        │  reads ↓
docs/project/                   ← CORE governance files (read once per session, cache them)
  01_REQUIREMENT.md             what to build (scope, roles, success criteria)
  02_ENVIRONMENT.md             install, versions, wireless ADB, capture machine state
  03_TECHNOLOGY.md              EVERY technology + why (search→pg_trgm/Elastic, etc.)
  04_DATABASE.md                schema, 20 tables, indexes, tenant isolation, migrations
  05_BACKEND.md                 FastAPI layering, auth, middleware, perf budget
  06_FRONTEND.md                Flutter arch, design system, responsiveness, animations, logo
  07_API.md                     59-endpoint contract (request/response/roles)
  08_VULNERABILITY.md           security gate — OWASP, tenant-leak tests (BLOCKING)
  09_ERROR_DEBUG.md             error catalogue + self-heal playbook
  10_TESTING.md                 unit/integration/widget + manual flows + gates
  11_DEPLOYMENT.md              docker, run loop, debug APK, wireless ADB install
  12_CHANGELOG.md               you append after every module + every build
        │  reads ↓
docs/modules/<NN_MODULE>/SPEC.md   ← ONE spec per feature module (18 modules)
        │  generates ↓
src/                            ← all real code (backend/ + frontend/ + infra/)
```

**Rule of reference:** a module SPEC never re-states a core rule — it **links** to it. Core
files are the single source of truth; modules are the application of those rules.

---

## 2. Module registry & build order

Build strictly top-to-bottom. A module is "done" only when its SPEC checklist + the global
gates (§4) pass. Each maps to `docs/modules/<dir>/SPEC.md`.

| #  | Module dir              | Depends on            | Layer            |
|----|-------------------------|-----------------------|------------------|
| 0  | 00_WELCOME_ONBOARDING   | —                     | Flutter UI       |
| 1  | 01_AUTHENTICATION       | 0                     | Full stack       |
| 2  | 02_DASHBOARD            | 1                     | Full stack       |
| 3  | 03_APPOINTMENTS         | 1,4,5                 | Full stack       |
| 4  | 04_CUSTOMERS            | 1                     | Full stack       |
| 5  | 05_SERVICES             | 1,17                  | Full stack       |
| 6  | 06_CALENDAR             | 3                     | Full stack       |
| 7  | 07_PAYMENTS             | 3,4                   | Full stack       |
| 8  | 08_EXPENSES             | 1                     | Full stack       |
| 9  | 09_WHATSAPP             | 3,4                   | Flutter + API    |
| 10 | 10_ANALYTICS            | 3,7                   | Full stack       |
| 11 | 11_SEARCH               | 3,4,7                 | Full stack       |
| 12 | 12_NOTIFICATIONS        | 1,17                  | Full stack       |
| 13 | 13_AUDIT                | 1                     | Full stack       |
| 14 | 14_BRANDING             | 1                     | Full stack       |
| 15 | 15_SUBSCRIPTION         | 1,17                  | Full stack       |
| 16 | 16_ASSISTANTS           | 1,13                  | Full stack       |
| 17 | 17_ADMIN_PANEL          | 1,15                  | Full stack       |

**Foundation pass (before module 0):** scaffold repo, run `02_ENVIRONMENT.md` capture, apply
`04_DATABASE.md` migrations, wire `05_BACKEND.md` skeleton (auth middleware, tenant guard,
audit hook, error handler), wire `06_FRONTEND.md` shell (theme, router, Dio, l10n).

---

## 3. Per-module build loop (repeat for every module)

```
1. READ   <module>/SPEC.md  +  the core files it links to (only those).
2. DB     apply/confirm tables & indexes  → 04_DATABASE.md
3. API    implement endpoints per contract → 05_BACKEND.md + 07_API.md
4. SECURE run security checklist           → 08_VULNERABILITY.md  (BLOCKING)
5. UI     build screens, responsive, animated → 06_FRONTEND.md
6. TEST   unit + widget + manual flow       → 10_TESTING.md  (BLOCKING)
7. AUDIT  confirm every CUD emits audit_log  → 13_AUDIT spec
8. LOG    append result + decisions          → 12_CHANGELOG.md
9. BUILD  run §5 build loop if module is UI-visible; verify on device
```

If any BLOCKING gate fails → open `09_ERROR_DEBUG.md`, apply the matching playbook, retry.
After 2 failed self-heal attempts on the same error → stop and surface it to the owner.

---

## 4. Global gates (every module must pass — non-negotiable)

- **Tenant isolation:** every query is scoped `WHERE tenant_id = :tenant_id`. A cross-tenant
  read test exists and passes. (`08_VULNERABILITY.md#tenant-leak`)
- **AuthZ:** endpoint enforces role from `07_API.md` "Roles Allowed".
- **Validation:** all input via Pydantic v2; all DB access via SQLAlchemy params (no raw SQL).
- **Audit:** every CREATE/UPDATE/DELETE writes `audit_logs` via the service-layer hook.
- **Responsiveness:** screen verified at 320, 360, 411, 600 (tablet), 768, 1024 dp widths.
- **Performance:** common API < 500 ms; dashboard load is one call + Redis cache.
- **i18n:** all user-facing strings come from ARB files (Tamil + English), never hard-coded.
- **Booking speed:** create-booking flow completable in < 30 s.

---

## 5. Build loop — ends in a debug APK (owner installs via wireless ADB)

This is the **finish line of every UI milestone**. Full procedure in `11_DEPLOYMENT.md`.

```bash
# Backend up (Docker) so the app has a live API
docker compose up -d db redis api          # see infra/docker-compose.yml

# Flutter quality gates
flutter analyze                            # 0 issues
flutter test                               # all green

# Build the debug APK
flutter build apk --debug --flavor dev \
  --dart-define=API_BASE_URL=http://<LAN_IP>:8000

# Output: build/app/outputs/flutter-apk/app-dev-debug.apk
```

**Wireless ADB install (owner's phone, same Wi-Fi):**
```bash
adb pair <PHONE_IP>:<PAIR_PORT>            # one-time, code from phone
adb connect <PHONE_IP>:5555
adb install -r build/app/outputs/flutter-apk/app-dev-debug.apk
```
The agent prints the exact `adb` commands with the detected LAN IP at the end of each build,
then appends a build entry to `12_CHANGELOG.md`.

---

## 6. Working rules for the agent

- **One source of truth:** schema lives in `04_DATABASE.md`; never redefine columns in a module.
- **Stack is fixed:** Flutter + FastAPI + PostgreSQL + Redis. Adding any library requires an
  entry in `03_TECHNOLOGY.md` with a one-line rationale **before** use.
- **No secrets in code:** all config via env (`.env`, `--dart-define`). See `02_ENVIRONMENT.md`.
- **Small, verifiable steps:** build a module, prove it on device, log it, move on.
- **Originality:** never copy AstroTalk assets/strings. Generate the logo per `06_FRONTEND.md`.
- **Honesty:** if a test fails, write the failure in the changelog — never mark a module done
  on a red gate.

---

## 7. Definition of Done (whole project)

All 18 modules green · all gates pass · `flutter analyze`/`flutter test`/backend `pytest`
clean · debug APK builds and installs over wireless ADB · `12_CHANGELOG.md` reflects reality.
