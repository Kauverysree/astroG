# 09_ERROR_DEBUG.md — Error catalogue & self-heal playbook

> When a gate fails, the agent opens this file, finds the matching symptom, applies the fix,
> retries. **Two failed self-heals on the same error → stop and surface to owner.** Append new
> errors here as they're discovered (this file grows with the project).

## How to self-heal
1. Read the exact error text + which step ([`00_CLAUDE.md §3`](../../.claude/00_CLAUDE.md)).
2. Match a row below. 3. Apply fix. 4. Re-run that step's gate. 5. Log the fix +
   root cause in [`12_CHANGELOG.md`](12_CHANGELOG.md).

## Backend / Python
| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| `alembic upgrade` fails / type mismatch | model ≠ schema in `04_DATABASE.md` | regenerate revision from model; ensure `pgcrypto`/`pg_trgm` extensions in first migration |
| 500 on every request | db/redis URL wrong, container down | check `.env`, `docker compose ps`, `/health` |
| 401 loop on valid login | JWT key mismatch / clock skew | confirm RS256 keypair paths; verify `exp`/`iat` in UTC |
| Cross-tenant data visible | query missing tenant filter | route through repo `scoped()`; add the cross-tenant test |
| 429 in tests | rate limit too tight for test runs | disable slowapi in test env / raise limits via settings |
| `asyncpg` "another operation in progress" | shared session across tasks | one session per request via dependency |
| Pydantic 422 unexpected | client/contract drift | align schema with `07_API.md`; never silently coerce |

## Flutter / Dart
| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| `flutter analyze` issues | lints / nullability | fix all; analyze must be 0 before build |
| Build runner errors (freezed/json) | stale generated files | `dart run build_runner build --delete-conflicting-outputs` |
| API calls fail on phone, ok on emulator | used `localhost` | set `--dart-define=API_BASE_URL=http://<LAN_IP>:8000`; backend on `0.0.0.0` |
| 401 not refreshing | Dio interceptor missing | ensure refresh-on-401 + token rotation in interceptor |
| Overflow / RenderFlex errors | fixed widths | use Flexible/Expanded/Wrap; test at 320–1024 dp ([`06_FRONTEND.md §3`](06_FRONTEND.md)) |
| Tamil text tofu/boxes | font missing | bundle Noto Sans Tamil; set in theme textTheme |
| Cleartext HTTP blocked | Android 9+ policy | dev `network_security_config` allowing only dev host |

## Android / wireless ADB
| Symptom | Cause | Fix |
|---------|-------|-----|
| `adb devices` empty | not paired / different subnet | re-pair; phone + PC on same Wi-Fi; `adb connect <ip>:5555` |
| `adb pair` fails | wrong code/port | use fresh code from Wireless debugging screen |
| install "INSTALL_FAILED_UPDATE_INCOMPATIBLE" | signature mismatch | `adb uninstall <appId>` then install |
| connection drops | phone Wi-Fi sleep | disable Wi-Fi sleep; reconnect `adb connect` |

## Docker / infra
| Symptom | Cause | Fix |
|---------|-------|-----|
| port 5432/6379 in use | local PG/Redis running | stop local service or remap ports in compose |
| api can't reach db | wrong service host | use compose service name `db`/`redis`, not localhost |

## Escalation
If unmatched or self-heal fails twice: capture the full error + step + last change, write it to
[`12_CHANGELOG.md`](12_CHANGELOG.md) under "Blocked", and ask the owner. Never fake a green gate.
