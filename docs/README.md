# Astrava — Automated Build Documentation

> **Astrava** — *"Your Cosmic Companion."* A reimagined, original astrology-consultation
> super-app. Functionally inspired by AstroTalk, but **100% unique** in brand, UI,
> copy, logo, and motion design. Built **Flutter + FastAPI + PostgreSQL**.

This `docs/` folder is the **single source of truth**. It is designed to be read and
executed by an autonomous coding agent (Claude Code) with **zero further input** until a
**debug APK** is built and installed on a physical device over **wireless ADB**.

---

## How the documents interconnect

```
                         ┌─────────────────────────┐
                         │   00-ORCHESTRATOR.md     │  ← START HERE (the brain)
                         │  rules · phases · gates  │
                         └────────────┬────────────┘
                                      │ reads & enforces
        ┌──────────────┬──────────────┼──────────────┬───────────────┐
        ▼              ▼              ▼              ▼               ▼
 01-TECH-STACK   02-ARCHITECTURE  03-DESIGN-SYSTEM 04-FEATURES   05-DATABASE
   (what)           (how it fits)   (look/feel/logo)  (what to build) (data model)
        │              │              │              │               │
        └──────────────┴──────┬───────┴──────────────┴───────┬───────┘
                              ▼                               ▼
                       06-API-CONTRACT  ←─ bridges ─→  07-BACKEND-FASTAPI
                              │                               │
                              ▼                               ▼
                       08-FRONTEND-FLUTTER  ───────────► 09-BUILD-DEPLOY
                                                          (debug APK + ADB)
```

Every document begins with a **`Linked docs`** block so the agent always knows where to
look next. Changes in one doc that affect another **must** be propagated — the
Orchestrator's **Sync Rules** (see [00-ORCHESTRATOR.md](00-ORCHESTRATOR.md)) enforce this.

---

## Reading / execution order

| # | Document | Purpose |
|---|----------|---------|
| 00 | [00-ORCHESTRATOR.md](00-ORCHESTRATOR.md) | Master rules, build phases, quality gates, **final APK build** |
| 01 | [01-TECH-STACK.md](01-TECH-STACK.md) | Every technology + the rule "feature → technology" mapping |
| 02 | [02-ARCHITECTURE.md](02-ARCHITECTURE.md) | System & module architecture, folder layout |
| 03 | [03-DESIGN-SYSTEM.md](03-DESIGN-SYSTEM.md) | Unique brand, logo spec, colors, motion, **responsiveness** |
| 04 | [04-FEATURES.md](04-FEATURES.md) | Screen-by-screen feature specs (welcome → end) |
| 05 | [05-DATABASE.md](05-DATABASE.md) | PostgreSQL schema, migrations, seed data |
| 06 | [06-API-CONTRACT.md](06-API-CONTRACT.md) | REST/WebSocket contract shared by FE & BE |
| 07 | [07-BACKEND-FASTAPI.md](07-BACKEND-FASTAPI.md) | FastAPI service spec & module map |
| 08 | [08-FRONTEND-FLUTTER.md](08-FRONTEND-FLUTTER.md) | Flutter app spec & module map |
| 09 | [09-BUILD-DEPLOY.md](09-BUILD-DEPLOY.md) | CI, env, **debug APK build + wireless ADB install** |

---

## The one command

> Hand the agent this line and nothing else:
>
> **"Read `docs/00-ORCHESTRATOR.md` and execute every phase to completion."**

The Orchestrator does the rest.
