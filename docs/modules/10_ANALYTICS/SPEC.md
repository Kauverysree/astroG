# Module 10 — Analytics Dashboard

> Full stack. Depends on: 03, 07. Core: [`07_API`](../../project/07_API.md) ·
> [`04_DATABASE`](../../project/04_DATABASE.md) · [`03_TECHNOLOGY`](../../project/03_TECHNOLOGY.md) (fl_chart).

## Screens (Flutter, `fl_chart`)
- **Booking trends** — line, 7/30/90-day toggle, peak days.
- **Revenue trends** — bar, 6 months, vs previous year, green growth / red decline.
- **Service popularity** — horizontal bar, top 10 by count+revenue, sortable.
- **Customer analytics** — new this month, repeat %, avg appts/customer, top 5 by revenue.
- **Assistant activity** — per-assistant created/edited/cancelled (**astrologer-only**).

## Endpoints ([`07_API`](../../project/07_API.md) #43–46)
`GET /analytics/booking-trends` (date_from/to, group_by day/week/month) · `/analytics/revenue`
(monthly + cash/upi split) · `/analytics/services` · `/analytics/customers`. All astrologer-only.

## Backend / DB
PostgreSQL `date_trunc` aggregation over `appointments`/`payments` with composite indexes
([`04_DATABASE`](../../project/04_DATABASE.md)); tenant-scoped; cache where hot.

## Acceptance / checklists
Charts match underlying data; assistant cannot access; responsive charts (reflow phone↔tablet);
Security ([`08 §8`](../../project/08_VULNERABILITY.md)) + Testing ([`10 §4`](../../project/10_TESTING.md)).
