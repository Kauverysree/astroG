# Module 05 — Service Management

> Full stack. Depends on: 01, 17 (master catalog by admin). Core:
> [`04_DATABASE`](../../project/04_DATABASE.md) · [`07_API`](../../project/07_API.md) ·
> [`01_REQUIREMENT §6`](../../project/01_REQUIREMENT.md) (the 24+20 seed list).

## Screens (Flutter)
- **List** — grouped by category (Astrology | Pooja & Homam); rows: Tamil name, English name,
  price, status toggle, edit; active/inactive colour coding.
- **Create/Edit** — name_en + name_ta (both required, **Tamil keyboard auto-switch** for ta
  field), description, category, price, duration (min), recurring-support toggle, active.
- **Import from master catalog** — browse global catalog (admin-seeded), one-tap add → pre-fills
  form (copies into tenant with `master_service_id`).
- **Activate/deactivate** — toggle on row; deactivated hidden from booking creation; **check
  pending bookings** before deactivate (confirm dialog).

## Endpoints ([`07_API`](../../project/07_API.md) #26–30)
`GET /services` (filter category/active) · `POST` · `PUT/{id}` · `DELETE/{id}` (soft) ·
`GET /services/master` (global catalog, **Redis 1 h**). GET includes `master_service_id` if
imported.

## DB ([`04_DATABASE`](../../project/04_DATABASE.md))
`services` — `tenant_id NULL` = master catalog entry; tenant copies reference
`master_service_id` (self-FK). Fully dynamic per tenant.

## Tech / rules
Tamil input → `flutter_localizations` + Noto Sans Tamil ([`06_FRONTEND`](../../project/06_FRONTEND.md)).
Keep service management **fully dynamic** (SRS strong recommendation).

## Acceptance / checklists
Both name fields enforced; deactivate guarded by pending-bookings check; master import works;
Security ([`08 §8`](../../project/08_VULNERABILITY.md)) + Testing ([`10 §4`](../../project/10_TESTING.md)).
