# 01_REQUIREMENT.md — What we are building

> Source: `Astro_G_SRS.pdf` + `AstroG_Dev_Tracker.pdf`. This file is the scope contract.
> Linked by: [`00_CLAUDE.md`](../../.claude/00_CLAUDE.md), every module SPEC.

## 1. Product
**ASTRO-G** — a multi-tenant SaaS appointment-booking and CRM platform for astrologers.
Replaces the manual notebook workflow of astrologers and their assistants. Phase 1 is an
**Android (Flutter) app + FastAPI backend + PostgreSQL**, cloud-synced, Tamil + English.

**Positioning:** a vertical SaaS CRM/operations platform for astrologers — *not* a generic
booking app. Optimise for assistant speed, elderly-friendly UX, Tamil usability.

## 2. Tenancy model
- One astrologer business = one **tenant**. Strict isolation of customers, bookings, payments,
  services, analytics, assistants, branding. **No tenant may ever read another tenant's data.**
- Isolation strategy: shared PostgreSQL, **row-level `tenant_id` filtering** on every table and
  every query (see [`04_DATABASE.md`](04_DATABASE.md)).

## 3. Roles (RBAC)
| Role           | Scope        | Can | Cannot |
|----------------|--------------|-----|--------|
| `master_admin` | Platform     | manage tenants, plans, master catalog, announcements, approve subscriptions, platform analytics, audit | — |
| `astrologer`   | Own tenant   | full tenant access: bookings, customers, services, pricing, assistants, analytics, branding, private notes, audit, export | manage other tenants |
| `assistant`    | Own tenant   | create/edit/delete bookings, view customers, update payment, send WhatsApp, public notes | private notes, subscriptions, branding, tenant config, delete account |

Assistant delete is limited to **pending** bookings; astrologer can delete any (soft delete only).

## 4. Phase-1 scope (build now)
Appointments · Customers · Services (dynamic + master catalog) · Calendar · Payments (Cash/UPI)
· Expenses · WhatsApp via deep-link templates · Analytics · Global search · Notifications/
announcements · Audit log · Branding (logo/theme/language/dark mode) · SaaS subscription
(Basic/Premium/Enterprise, Razorpay + manual) · Assistant management · SaaS admin panel ·
RBAC · Tamil+English · Dark mode.

## 5. Out of scope (Phase 1 — do NOT build)
AI engine · video consultation · automated WhatsApp Business API · customer self-booking ·
Kundli generation · attachment/file storage · voice notes · iOS app · offline mode ·
multi-branch. (Roadmap only — see SRS §18. Keep code **API-ready** for these but ship none.)

## 6. Supported service types (seed the master catalog)
24 astrology services (Jadhagam Reading, Prasannam, Marriage Matching, Numerology, Vastu,
Muhurtham, Dosham, Nadi, Palm/Face reading, etc.) + 20 pooja/homam services (Ganapathy Homam,
Lakshmi Pooja, Navagraha Homam, House Warming, Rahu Ketu Pooja, etc.). Full list in SRS §4 →
encode as seed data referenced by [`05_SERVICES`](../modules/05_SERVICES/SPEC.md).

## 7. Success metrics (what "good" means)
Astrologers onboarded · MRR · daily active astrologers · bookings processed · retention ·
booking completion rate · payment-tracking accuracy. **Booking creation < 30 s** is the headline
UX metric.

## 8. Non-functional requirements
- **Performance:** common API < 500 ms; optimised search; fast booking.
- **Scalability:** multi-tenant, horizontally scalable, microservice-ready modular monolith,
  CDN-ready frontend, future-AI ready.
- **Reliability:** error handling, logging/monitoring, recovery.
- **Usability:** elderly-friendly, large touch targets, Tamil-friendly, minimal learning curve.
- **Accessibility:** Tamil font readability, dark mode, large-font support.
- **Security:** see [`08_VULNERABILITY.md`](08_VULNERABILITY.md).

## 9. Assumptions (locked decisions)
PostgreSQL primary · Redis cache · REST (not GraphQL) · modular monolith first · Android first ·
no attachments P1 · India timezone (Asia/Kolkata) · WhatsApp Business API deferred · 1 business =
1 tenant · single branch · Razorpay for recurring · no offline · no AI · no voice notes P1.
