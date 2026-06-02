# Module 09 — WhatsApp Integration (deep-link, Phase 1)

> Flutter + API. Depends on: 03, 04. Core: [`03_TECHNOLOGY`](../../project/03_TECHNOLOGY.md)
> (capability map) · [`07_API`](../../project/07_API.md) · [`04_DATABASE`](../../project/04_DATABASE.md).
> Phase 1 = **click-to-WhatsApp deep links only**; Business API is future ([`01_REQUIREMENT §5`](../../project/01_REQUIREMENT.md)).

## Features (Flutter)
- **WhatsApp button** on booking detail + customer profile → opens WhatsApp with customer mobile
  prefilled + chosen template, via `url_launcher` `https://wa.me/{mobile}?text={encoded}`.
- **Templates** (ta + en), variables filled client-side before launch:
  - Appointment confirmation: `Dear {name}, Your {service} appointment is confirmed on {date} at
    {time}. Contact: {mobile}.`
  - Payment reminder: `Dear {name}, Pending payment of ₹{amount} for {service} on {date}…`
  - Follow-up: `Dear {name}, follow-up for your {service} consultation…`
- Language from customer's `language_pref`. Astrologer can customise template text in settings.

## Endpoints ([`07_API`](../../project/07_API.md) #41–42)
`GET /whatsapp/templates` (active templates for tenant; global defaults if none) ·
`PUT /whatsapp/templates/{key}` (astrologer customises).

## DB ([`04_DATABASE`](../../project/04_DATABASE.md))
`whatsapp_templates` — `tenant_id NULL` = system default; `language` ta/en; `{variable}` text.

## Acceptance / checklists
Deep link opens correct chat with encoded prefilled text; correct language template; customisation
persists; Security ([`08 §8`](../../project/08_VULNERABILITY.md)) + Testing ([`10 §4`](../../project/10_TESTING.md)).
