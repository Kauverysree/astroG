# Module 02 — Dashboard

> Full stack. Depends on: 01. Core: [`06_FRONTEND`](../../project/06_FRONTEND.md) ·
> [`05_BACKEND`](../../project/05_BACKEND.md) · [`07_API`](../../project/07_API.md) ·
> [`04_DATABASE`](../../project/04_DATABASE.md).

## Purpose
Home screen; one fast aggregate call. Headline UX: launch the **< 30 s** booking via FAB.

## Widgets (Flutter)
Today's bookings (tap→filter list) · Upcoming (next 5, sorted asc, tap→detail) · Monthly revenue
(paid+partial, %vs last month, tap→payments) · Pending payments (count+total, amber/red, threshold
alert >5) · **Quick-booking FAB** (bottom sheet, essential fields) · Top services chips (top 5 this
month) · Announcement banner (dismissible/session, tap→modal).

## Endpoints ([`07_API`](../../project/07_API.md) #11–12)
`GET /dashboard/summary` → `{today_count, upcoming_appointments[], monthly_revenue,
pending_payment_total, pending_payment_count, top_services[]}` (tenant-scoped, **Redis 5 min**).
`GET /dashboard/trends` → 30-day booking counts + 6-month revenue (mini charts).

## Backend / DB
Single aggregation query; rely on indexes `appointments(tenant_id, appointment_datetime)` and
`payments(tenant_id, payment_date, payment_status)` ([`04_DATABASE`](../../project/04_DATABASE.md)).
Critical for **sub-500 ms** load.

## Acceptance / checklists
Real-time badge update on booking create (invalidate cache); responsive (phone single column,
tablet grid); dark mode; Security + Testing checklists ([`08 §8`](../../project/08_VULNERABILITY.md) /
[`10 §4`](../../project/10_TESTING.md)).
