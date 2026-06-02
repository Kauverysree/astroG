# Module 03 — Appointment Management

> Full stack. Depends on: 01, 04 (customers), 05 (services). The core domain module. Core:
> [`04_DATABASE`](../../project/04_DATABASE.md) · [`05_BACKEND`](../../project/05_BACKEND.md) ·
> [`07_API`](../../project/07_API.md) · [`06_FRONTEND`](../../project/06_FRONTEND.md).

## Screens (Flutter)
- **Booking list** — tabs All/Pending/Confirmed/Completed/Cancelled; cards (time large, name,
  service chip, payment badge, assistant initials); swipe → confirm/cancel; pull-to-refresh;
  Riverpod + lazy loading.
- **Create booking (3 steps, < 30 s)** — ①Customer (debounced search ≥2 chars, inline new,
  last-visit) ②Service & schedule (categorized dropdown, type selector offline/phone/home/
  temple/pooja, date+time picker with **conflict check on time select**, duration auto-fill)
  ③Payment & notes (fee auto, advance, mode cash/upi, public notes, **private notes
  astrologer-only**, assign assistant).
- **Detail** — all fields + actions Edit/Complete/Reschedule/Cancel/WhatsApp + audit trail
  (last edited by/when); role-based button visibility.
- **Edit** — prefilled, track changes for audit, reschedule re-checks conflict; can't edit
  cancelled.
- **Conflict modal** — overlapping appt details; Change time / Override (astrologer only) /
  Cancel.
- **Follow-up** — flag + date → dashboard due badge + follow-up list.
- **Recurring** — pattern weekly/biweekly/monthly, end date, preview next 5, confirm creates all.

## Endpoints ([`07_API`](../../project/07_API.md) #13–19)
POST/GET/GET{id}/PUT/DELETE `/appointments` · `POST /appointments/check-conflict` ·
`POST /appointments/recurring`.
- create validates tenant, conflict, customer+service exist, payment; returns full obj +
  generated `booking_id` (`APT-{prefix}-{YYYYMMDD}-{seq}`).
- delete = **soft** only; assistant pending-only, astrologer any; logs reason.
- conflict: ±30 min window, `exclude_appointment_id` for edits. recurring: max 52.

## DB ([`04_DATABASE`](../../project/04_DATABASE.md))
`appointments` (partition by tenant_id; indexes incl. `(tenant_id, appointment_datetime, status)`)
+ `recurring_rules`. Links customer/service/payment/users.

## Acceptance / checklists
Every field change emits audit_log; private_notes hidden from assistant (server + UI); conflict
prevents double-book; responsive incl. tablet two-pane (list↔detail); Security
([`08 §8`](../../project/08_VULNERABILITY.md), tenant-leak 404) + Testing
([`10 §4`](../../project/10_TESTING.md), incl. < 30 s manual flow).
