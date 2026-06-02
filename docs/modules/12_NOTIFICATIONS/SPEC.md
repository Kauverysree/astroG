# Module 12 — Notifications & Announcements

> Full stack. Depends on: 01, 17 (admin authors announcements). Core:
> [`07_API`](../../project/07_API.md) · [`04_DATABASE`](../../project/04_DATABASE.md).

## Screens (Flutter)
- **Announcement list** — cards: title, body preview, date, type badge (feature/festival/
  maintenance); unread count badge on bottom nav.
- **Announcement detail** — rich text, CTA button if present (e.g. Upgrade Plan); mark read on open.
- **Subscription expiry banner** — ≤7 days → persistent amber on dashboard; expired → block +
  show subscription screen (ties to module 15 middleware).

## Endpoints ([`07_API`](../../project/07_API.md) #48–49)
`GET /announcements` → active for tenant (global + tenant-specific) with `unread_count`,
`is_read` · `POST /announcements/{id}/read`. Authoring is admin (`POST /admin/announcements`,
module 17).

## DB ([`04_DATABASE`](../../project/04_DATABASE.md))
`announcements` (`target_tenant_id NULL` = global) + `announcement_reads(announcement_id, user_id,
read_at)`. Check on app launch + daily.

## Acceptance / checklists
Global + targeted delivery; read state per user; expiry banner logic; sanitise rich-text body
(XSS, [`08_VULNERABILITY §4`](../../project/08_VULNERABILITY.md)); Security + Testing checklists.
