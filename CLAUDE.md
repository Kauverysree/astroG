# ASTRO-G — project entry

This repo is **spec-driven**. Before doing anything, read the orchestrator and follow it:

➡️ **[.claude/00_CLAUDE.md](.claude/00_CLAUDE.md)** — rules, build order, gates, and the build
loop that ends in a **debug APK** installed over wireless ADB.

- Core governance files: [docs/project/](docs/project/) (01–12)
- Per-feature specs: [docs/modules/](docs/modules/) (00–17)
- Map of everything: [docs/README.md](docs/README.md)

**Stack:** Flutter (Android) · FastAPI (Python) · PostgreSQL 16 · Redis 7. Multi-tenant SaaS for
astrologers. Do not invent requirements — every line of code traces to a `.md` spec.
