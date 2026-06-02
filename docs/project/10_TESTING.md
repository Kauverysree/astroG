# 10_TESTING.md — Test strategy & gates (BLOCKING)

> A module is done only when its tests pass. Linked by [`00_CLAUDE.md §3/§4`](../../.claude/00_CLAUDE.md).

## 1. Backend (pytest + httpx async)
- **Unit:** services (booking conflict, recurring expansion ≤52, payment pending calc,
  duplicate-mobile, merge transaction, subscription grace).
- **Integration (API):** per endpoint — happy path, validation 422, authz 403, **tenant-leak
  404**, rate-limit 429. Use a test DB (compose `db_test`) + transaction rollback per test.
- **Required security test each module:** cross-tenant read returns 404 ([`08_VULNERABILITY.md`](08_VULNERABILITY.md)).
- Run: `pytest -q`. Gate: all green, no skips on critical paths.

## 2. Frontend (flutter test)
- **Widget tests:** key screens render; status badges colour correctly; forms validate (mobile
  10-digit, min-8 password); conflict modal appears; role-based widget visibility (assistant
  cannot see private notes / admin items).
- **Responsiveness tests:** pump at sizes 320/360/411/600/768/1024 dp → **no overflow** (assert
  no `RenderFlex` errors), two-pane appears ≥840 dp.
- **Golden (optional):** splash, dashboard, booking card light+dark.
- Run: `flutter analyze` (0 issues) + `flutter test`.

## 3. Manual flows (run on device after build — owner-verifiable)
1. Splash → token check → Login (mobile+password) → role-correct dashboard.
2. **Create booking in < 30 s** (customer search → service → schedule w/ conflict check →
   payment → save) → appears on dashboard + calendar.
3. Edit/reschedule (conflict re-check) → audit entry visible.
4. Payment update (partial → paid) → dashboard pending count drops.
5. WhatsApp deep link opens with prefilled ta/en template.
6. Search by mobile → customer + bookings + payments grouped.
7. Language toggle ta⇄en (UI + WhatsApp template) live; dark mode toggle.
8. Subscription expiry banner; admin approves manual payment → access restored.
9. Assistant login: restricted (no private notes, no subscription, delete pending-only).

## 4. Per-module test checklist (copy into SPEC)
- [ ] service unit tests · [ ] API integration (happy/validation/authz/**tenant-leak**/rate)
- [ ] widget render + form validation + role visibility
- [ ] responsive no-overflow at all widths · [ ] audit entry asserted on CUD
- [ ] manual flow for this module passes on device

## 5. CI (when configured — [`11_DEPLOYMENT.md`](11_DEPLOYMENT.md))
GitHub Actions: backend `pytest` + `bandit`/`pip-audit`; frontend `flutter analyze` +
`flutter test`; build debug APK artifact. Block merge on red.
