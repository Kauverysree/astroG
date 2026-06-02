# Module 16 — Assistant Management

> Full stack. Depends on: 01, 13. Core: [`04_DATABASE`](../../project/04_DATABASE.md) (assistants
> = users rows) · [`07_API`](../../project/07_API.md) · [`15_SUBSCRIPTION`](../15_SUBSCRIPTION/SPEC.md)
> (plan max_assistants).

## Screens (Flutter, astrologer-only)
- **List** — assistants under tenant; rows: name, mobile, active bookings today, last active,
  status; toggle activate/deactivate.
- **Create/Edit** — full name, mobile, password (auto-gen or manual); role auto = assistant;
  activate-now toggle.
- **Activity** — per-assistant stats (bookings created today/week, edits, cancellations) from
  audit data.

## Endpoints ([`07_API`](../../project/07_API.md) #54–56)
`GET /assistants` · `POST /assistants` (create user role=assistant under tenant — **enforce plan
`max_assistants`**) · `PUT /assistants/{id}` (update/status). Soft deactivate.

## DB ([`04_DATABASE`](../../project/04_DATABASE.md))
No separate table — `users` rows with `role='assistant'`, same `tenant_id`. Activity via a
`assistant_activity_summary` **view** aggregating `audit_logs`.

## Acceptance / checklists
Plan-based assistant cap enforced (reject over limit); activity derived from audit; assistant
restrictions consistent with [`01_AUTHENTICATION`](../01_AUTHENTICATION/SPEC.md); Security
([`08 §8`](../../project/08_VULNERABILITY.md)) + Testing ([`10 §4`](../../project/10_TESTING.md)).
