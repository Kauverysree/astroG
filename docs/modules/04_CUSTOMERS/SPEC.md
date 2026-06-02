# Module 04 — Customer Management

> Full stack. Depends on: 01. Core: [`04_DATABASE`](../../project/04_DATABASE.md) ·
> [`07_API`](../../project/07_API.md) · [`05_BACKEND`](../../project/05_BACKEND.md) ·
> [`06_FRONTEND`](../../project/06_FRONTEND.md).

## Screens (Flutter)
- **List** — searchable (debounced name+mobile), sorted by last appointment; rows: name, mobile,
  total-visits badge, last visit, tag chips; tag filter chips (VIP/Frequent/Pending/Follow-up,
  multi-select, live).
- **Create/Edit** — name, mobile (primary, 10-digit validated, **duplicate check on blur**), alt
  mobile, address, language pref, category, notes, tags, follow-up date.
- **Detail** — profile card + tabs Appointment history / Payment history / Analytics; quick
  actions New Booking / WhatsApp / Edit / Add Tag / Mark VIP.
- **Per-customer analytics** — total paid, visits, most-booked service, avg gap, pending; paid vs
  pending bar.
- **Duplicate merge** — existing vs new; Use Existing / Merge / Create Anyway; merge combines
  history (irreversible, confirm).

## Endpoints ([`07_API`](../../project/07_API.md) #20–25)
POST/GET/GET{id}/PUT `/customers` · `POST /customers/merge` · `GET /customers/search`.
- create: duplicate mobile within tenant → **409** `{existing_customer_id}` ([`07_API`](../../project/07_API.md)).
- list: computed `total_appointments,total_paid,pending_amount` via LEFT JOINs; paginated.
- search: top 10, Redis 1 min, used by booking autocomplete.
- merge: DB transaction (all-or-nothing), transfer appts/payments/notes, soft-delete source, audit.

## DB ([`04_DATABASE`](../../project/04_DATABASE.md))
`customers` (index `(tenant_id, mobile_number)`, **trigram** on name) + `customer_tags`.

## Acceptance / checklists
Duplicate detection real-time; merge atomic & audited; computed stats correct; responsive +
tablet two-pane; Security ([`08 §8`](../../project/08_VULNERABILITY.md)) + Testing
([`10 §4`](../../project/10_TESTING.md)).
