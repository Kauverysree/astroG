# Module 14 — Branding & Customization

> Full stack. Depends on: 01. Core: [`06_FRONTEND`](../../project/06_FRONTEND.md) (design system,
> presets, dark mode, i18n) · [`07_API`](../../project/07_API.md) · [`04_DATABASE`](../../project/04_DATABASE.md).

## Screens (Flutter, Settings)
- **Branding** — logo upload (`image_picker` + compress ≤2 MB), display name; preview in header +
  WhatsApp templates.
- **Theme** — primary colour from **6 spiritual presets** (saffron/maroon/gold/teal/indigo/green);
  MaterialColor generated from seed; applied to header + accents.
- **Dark mode** — System/Light/Dark; applies immediately; persists (SharedPreferences,
  `ThemeMode`).
- **Language** — Tamil/English toggle; **hot reload locale** (no restart) for UI, date formats,
  and WhatsApp template language.

## Endpoints ([`07_API`](../../project/07_API.md) #51–53)
`GET /tenant/branding` · `PUT /tenant/branding` (display_name, logo_url, primary_color,
language_pref, dark_mode_default) · `POST /tenant/branding/logo` (multipart).

## DB ([`04_DATABASE`](../../project/04_DATABASE.md))
`tenant_branding` — one row per tenant (PK = tenant_id).

## Acceptance / checklists
Live theme/locale switch; logo compressed + validated (MIME, size); branding reflected app-wide;
Security ([`08 §8`](../../project/08_VULNERABILITY.md), upload validation) + Testing ([`10 §4`](../../project/10_TESTING.md)).
