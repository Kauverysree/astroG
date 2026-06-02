# Module 08 — Expense Management

> Full stack. Depends on: 01. Core: [`04_DATABASE`](../../project/04_DATABASE.md) ·
> [`07_API`](../../project/07_API.md).

## Screens (Flutter)
- **Add/Edit** — amount, category (Pooja materials/Priest/Travel/Event/Misc), description, date,
  receipt note; quick-add minimal fields.
- **List** — sorted by date, category filter chips, monthly total at top.
- **Analytics** — monthly Revenue vs Expenses → **Net Profit** indicator (bar chart, `fl_chart`).

## Endpoints ([`07_API`](../../project/07_API.md) #37–40)
`POST /expenses` · `GET /expenses` (date/category filter) · `PUT /expenses/{id}` · `DELETE`
(soft). All **astrologer-only**, tenant-scoped.

## DB ([`04_DATABASE`](../../project/04_DATABASE.md))
`expenses` — category enum, soft delete.

## Acceptance / checklists
Net-profit pulls revenue from payments + expenses; astrologer-only enforced; responsive;
Security ([`08 §8`](../../project/08_VULNERABILITY.md)) + Testing ([`10 §4`](../../project/10_TESTING.md)).
