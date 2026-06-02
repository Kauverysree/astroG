# Module 11 — Search & Filter

> Full stack. Depends on: 03, 04, 07. Core: [`03_TECHNOLOGY`](../../project/03_TECHNOLOGY.md)
> (search→pg_trgm now / Elasticsearch later) · [`07_API`](../../project/07_API.md) ·
> [`04_DATABASE`](../../project/04_DATABASE.md).

## Screens (Flutter)
- **Global search** — bar accessible from all screens; debounced 300 ms, min 2 chars; searches
  customers (name/mobile), bookings (booking_id/customer), payments; results grouped by category.
- **Result cards** — sections Customers / Bookings / Payments; tap → entity detail.
- **Advanced booking filters** — drawer: date range, status multi-select, service, appointment
  type, payment status, assigned assistant; applied filters as dismissible chips.

## Endpoints ([`07_API`](../../project/07_API.md) #47)
`GET /search?q=&type=` → grouped results, **max 5 per category**, tenant-scoped. Primary search
priority: mobile → name → service → date.

## Backend / DB ([`04_DATABASE`](../../project/04_DATABASE.md))
GIN `tsvector` on `customers.name`; index `customers.mobile_number`; index
`appointments.booking_id`; `pg_trgm` fuzzy name (`CREATE EXTENSION pg_trgm`). **Abstract behind a
`SearchService` interface** so Elasticsearch can replace Postgres later without touching callers
([`03_TECHNOLOGY §E`](../../project/03_TECHNOLOGY.md)).

## Acceptance / checklists
Fuzzy + exact match; grouped + capped; fast; future-swap interface present; Security
([`08 §8`](../../project/08_VULNERABILITY.md)) + Testing ([`10 §4`](../../project/10_TESTING.md)).
