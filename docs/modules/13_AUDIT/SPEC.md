# Module 13 — Audit Log

> Full stack. Depends on: 01. Cross-cutting: the **audit hook** is used by every module's
> service layer. Core: [`05_BACKEND §5`](../../project/05_BACKEND.md) ·
> [`04_DATABASE`](../../project/04_DATABASE.md) · [`07_API`](../../project/07_API.md).

## Screens (Flutter, astrologer-only)
- **Audit list** — chronological tracked actions (booking edits, deletions, payment updates,
  login events); filter by action type / user / date range.
- **Entry detail** — action, performed by, timestamp, previous vs new (**JSON diff**),
  human-readable change description.

## Backend
- **Audit service** `record(action_type, entity_type, entity_id, previous, new, request)` called
  **inside the service layer** (not API handler) after every CREATE/UPDATE/DELETE on
  appointments/customers/payments/expenses/services, and on LOGIN/LOGOUT.
- Auto-captures `previous_value`/`new_value` (JSONB), `ip_address`, `device_info`.

## Endpoints ([`07_API`](../../project/07_API.md) #50)
`GET /audit-logs` — paginated; filters action_type/user_id/entity_type/date_from/date_to;
returns actor, action, entity, timestamp, diff. Astrologer-only.

## DB ([`04_DATABASE`](../../project/04_DATABASE.md))
`audit_logs` — BIGSERIAL, JSONB diffs, `inet` ip, **partitioned by month** (high insert volume).

## Acceptance / checklists
Every CUD across modules produces an entry (assert in each module's tests); diff readable;
astrologer-only; Security ([`08 §8`](../../project/08_VULNERABILITY.md)) + Testing ([`10 §4`](../../project/10_TESTING.md)).
This module's hook is a **global gate** ([`00_CLAUDE §4`](../../../.claude/00_CLAUDE.md)).
