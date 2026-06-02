# Module 17 — SaaS Admin Panel (master_admin)

> Full stack, **cross-tenant**. Depends on: 01, 15. Core: [`07_API`](../../project/07_API.md) ·
> [`04_DATABASE`](../../project/04_DATABASE.md) · [`08_VULNERABILITY`](../../project/08_VULNERABILITY.md)
> (admin is the only cross-tenant scope). Admin screens hidden from regular users; separate token scope.

## Screens (Flutter, admin-only)
- **Platform dashboard** — total/active tenants, MRR, new signups this month, expiring subs,
  support-request alerts.
- **Tenant management** — list (filter active/suspended/trial/expired); detail: subscription,
  user count, booking count; activate/suspend.
- **Announcement management** — create global or tenant-targeted (title/body/type/validity),
  preview before publish.
- **Master catalog management** — add/edit/deactivate master services (these appear in
  astrologer import, module 05).
- **Subscription approval** — pending manual payment requests; Approve→activate, Reject→notify;
  manual plan override.

## Endpoints ([`07_API`](../../project/07_API.md) #5–10)
`GET/POST /admin/tenants` · `PUT /admin/tenants/{id}` · `GET /admin/analytics` ·
`POST /admin/announcements` · `PUT /admin/subscriptions/{id}/approve`. All require
`role=master_admin`.

## DB ([`04_DATABASE`](../../project/04_DATABASE.md))
`tenants` (root), `plans`, `subscriptions`, `announcements`, master `services` (tenant_id NULL).
Admin creates tenants (onboard astrologer) with timezone default Asia/Kolkata.

## Acceptance / checklists
master_admin-only; cross-tenant aggregation correct & **not leaking into tenant endpoints**;
admin screens hidden from astrologer/assistant; Security ([`08 §8`](../../project/08_VULNERABILITY.md))
+ Testing ([`10 §4`](../../project/10_TESTING.md)). This is the only module permitted cross-tenant reads.
