# Module 06 — Calendar

> Full stack. Depends on: 03. Core: [`06_FRONTEND`](../../project/06_FRONTEND.md) ·
> [`07_API`](../../project/07_API.md) · [`04_DATABASE`](../../project/04_DATABASE.md).

## Screens (Flutter)
- **Monthly** — `table_calendar` grid; colour dots: busy(red)/light(green)/very busy(dark red);
  tap date → daily slide-in.
- **Daily timeline** — custom painter, 6am–10pm, 30-min slots; booked = colored block with
  customer+service; tap → booking detail.
- **Weekly** — 7-column grid with per-day counts; tap column → daily.
- **Quick add** — long-press empty slot → quick booking sheet prefilled with date+time.
- **Filter** — chips All/Offline/Phone/Home/Pooja highlight matching slots.

## Endpoints ([`07_API`](../../project/07_API.md) #31–32)
`GET /calendar/month` → `{date:{total,confirmed,pending}}` (dot rendering, **Redis**, invalidate
on appointment CUD) · `GET /calendar/day` → all appts for date, sorted, with customer/service/
status.

## DB ([`04_DATABASE`](../../project/04_DATABASE.md))
Calendar index `appointments(tenant_id, DATE(appointment_datetime))` partial WHERE not
deleted/cancelled.

## Tech
`table_calendar`; custom painter for timeline.

## Acceptance / checklists
Dots/counts accurate; cache invalidation on booking change; conflict alerts reuse module-03
check; responsive (month grid reflows, tablet shows month+day side-by-side); Security/Testing
checklists ([`08`](../../project/08_VULNERABILITY.md)/[`10`](../../project/10_TESTING.md)).
