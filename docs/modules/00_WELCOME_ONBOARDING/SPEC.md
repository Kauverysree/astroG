# Module 00 — Welcome & Onboarding

> Layer: Flutter UI. Depends on: none. Governed by core files — read those, don't restate them:
> UX/design [`../../project/06_FRONTEND.md`](../../project/06_FRONTEND.md) · stack
> [`../../project/03_TECHNOLOGY.md`](../../project/03_TECHNOLOGY.md) · rules
> [`../../../.claude/00_CLAUDE.md`](../../../.claude/00_CLAUDE.md).

## Purpose
First-run experience + brand identity: splash, onboarding carousel, original ASTRO-G logo. Sets
the "traditional spiritual × modern SaaS, minimal smooth animation" tone for the whole app.

## Screens
1. **Splash** — original logo, saffron→gold gradient reveal on navy (~2 s), then route by token
   validity (valid → Dashboard, else → Login). Uses Lottie/AnimatedContainer; checks
   `flutter_secure_storage` for token, calls `/auth/refresh`.
2. **Onboarding carousel** (first launch only) — 3 slides: *Manage Bookings · Track Payments ·
   Analytics*. Skip on all slides. Last slide has **Tamil/English toggle** (saves
   `language_pref` to SharedPreferences + backend profile on first login). Store
   `onboarding_seen` flag. Staggered fade animations only.

## Logo (unique artwork — deliverable)
Original ASTRO-G mark: stylised trident/"G" monogram inside a subtle zodiac ring, saffron→gold
on navy; monochrome dark variant. Outputs: `assets/logo/astrog_logo.svg`, PNG density buckets,
adaptive launcher icon via `flutter_launcher_icons`. **No derivation from AstroTalk or any brand**
([`06_FRONTEND.md §5`](../../project/06_FRONTEND.md)).

## Tech
`shared_preferences` (flags/locale), `flutter_secure_storage` (token), `lottie`/`flutter_animate`,
`go_router` (initial redirect), `flutter_localizations`.

## Acceptance
- Splash ≤2 s then correct route; carousel only on first launch; language choice persists;
  responsive 320–1024 dp ([`06_FRONTEND.md §3`](../../project/06_FRONTEND.md)); large touch targets.
- Checklists: copy Security ([`08_VULNERABILITY.md §8`](../../project/08_VULNERABILITY.md)) — minimal
  here (no PII) — and Testing ([`10_TESTING.md §4`](../../project/10_TESTING.md)) widget + responsive.
