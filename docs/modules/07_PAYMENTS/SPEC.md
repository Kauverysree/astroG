# Module 07 — Payment Management

> Full stack. Depends on: 03, 04. Core: [`04_DATABASE`](../../project/04_DATABASE.md) ·
> [`07_API`](../../project/07_API.md) · [`03_TECHNOLOGY`](../../project/03_TECHNOLOGY.md).

## Screens (Flutter)
- **List** — tabs All/Paid/Partial/Pending/Overdue; rows: customer, service, amount, paid,
  pending, date, colour-coded status badge.
- **Detail/update** — booking ref, service, total, advance, balance, mode, date; actions Mark
  Paid / Update / Add Partial.
- **Quick update sheet** — amount, mode (Cash/UPI), date; one-tap (from booking or list).
- **Analytics** — monthly revenue bar (`fl_chart`), Cash vs UPI pie, top-5 paying customers, CSV
  export button. UPI shows **QR generation hint** (`qr_flutter`).

## Endpoints ([`07_API`](../../project/07_API.md) #33–36)
`GET /payments` (filter status/date/mode) · `GET /payments/{id}` · `PUT /payments/{id}` ·
`GET /payments/export` (CSV date range, stream for large sets, astrologer-only). Payments are
created with bookings (module 03).

## DB ([`04_DATABASE`](../../project/04_DATABASE.md))
`payments` — `booking_id` unique FK; `pending_amount = total − paid` (computed); mode cash/upi;
status pending/partial/paid. Cancelling a booking triggers payment status review (module 03).

## Acceptance / checklists
Pending math correct; status transitions update dashboard pending count (cache invalidate);
export audited; responsive charts; Security ([`08 §8`](../../project/08_VULNERABILITY.md)) + Testing
([`10 §4`](../../project/10_TESTING.md)).
