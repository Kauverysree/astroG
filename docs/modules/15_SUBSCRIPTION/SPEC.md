# Module 15 — SaaS Subscription

> Full stack. Depends on: 01, 17. Core: [`05_BACKEND §8`](../../project/05_BACKEND.md)
> (enforcement middleware) · [`07_API`](../../project/07_API.md) · [`04_DATABASE`](../../project/04_DATABASE.md)
> · [`03_TECHNOLOGY`](../../project/03_TECHNOLOGY.md) (Razorpay).

## Screens (Flutter)
- **Current plan** — name, validity dates, feature list, next renewal, days-remaining progress.
- **Plan comparison** — 3 cards Basic/Premium/Enterprise, feature table, highlight current,
  Upgrade/Downgrade.
- **Manual renewal** — UPI reference entry + screenshot upload → submit for admin verification.
- **Free trial** — trial banner + countdown; expiry modal with upgrade prompt.

## Endpoints ([`07_API`](../../project/07_API.md) #57–59)
`GET /subscription/current` → `{plan_name,start,end,is_trial,features,days_remaining}` ·
`GET /subscription/plans` · `POST /subscription/payment-upload` (reference + optional image →
`subscription_payment_request`; admin approves via #10).

## Enforcement middleware ([`05_BACKEND §8`](../../project/05_BACKEND.md))
Every tenant request checks cached sub status; **expired + past 3-day grace → 402 Payment
Required**; auth + subscription endpoints exempt. Cache status in **Redis 1 h**.

## DB ([`04_DATABASE`](../../project/04_DATABASE.md))
`plans` (max_assistants, features JSONB) + `subscriptions` (status active/expired/suspended,
is_trial, payment_method). Razorpay for recurring; manual UPI in Phase 1 (admin verifies).

## Acceptance / checklists
402 after grace; plan limits readable by other modules (assistant cap → module 16); admin
approval activates; Security ([`08 §8`](../../project/08_VULNERABILITY.md)) + Testing ([`10 §4`](../../project/10_TESTING.md)).
