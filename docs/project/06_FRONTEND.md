# 06_FRONTEND.md — Flutter architecture, design system, responsiveness, animation, logo

> The app's look, feel, structure and **originality rules**. Reference *feel* only: AstroTalk.
> Everything original. Linked by every UI module. Stack: [`03_TECHNOLOGY.md`](03_TECHNOLOGY.md).

## 1. Architecture (feature-first)
```
src/frontend/lib/
  core/        # theme, router(go_router+guards), dio client+interceptors, env, storage, l10n
  shared/      # reusable widgets (AppButton, AppCard, ResponsiveScaffold, StatusBadge, charts)
  features/<module>/
    data/      # dio repositories + freezed models (mirror 07_API.md)
    application/ # riverpod providers/notifiers (state)
    presentation/ # screens + widgets
  l10n/        # app_en.arb, app_ta.arb
  main.dart
```
- **State:** Riverpod. **Routing:** GoRouter with role guards (astrologer/assistant/admin
  redirect). **Network:** Dio + interceptors (attach JWT, refresh on 401, map errors).
- Models via `freezed` + `json_serializable`, generated from [`07_API.md`](07_API.md) shapes.

## 2. Design system (original, spiritual + modern SaaS)
- **Brand:** "ASTRO-G". Mood: traditional spiritual warmth × clean modern SaaS, minimal clutter.
- **Palette (seed-generated Material 3):** primary **saffron `#E8821E`**, deep **navy `#1C2541`**,
  gold accent `#D4AF37`, success `#2E9E6B`, warning amber `#F2A100`, danger `#D7263D`,
  surfaces neutral. Tenant can override primary via 6 spiritual presets (saffron/maroon/gold/
  teal/indigo/green) — see [`14_BRANDING`](../modules/14_BRANDING/SPEC.md).
- **Typography:** Headings *Noto Serif* (spiritual), body *Noto Sans*, **Tamil → Noto Sans Tamil**
  (high readability for elderly users). Large default text scale; respect system font scaling.
- **Components (in `shared/`):** AppScaffold, AppButton (≥48 dp touch), AppCard, StatusBadge
  (colour-coded payment/booking status), AppBottomSheet (quick booking/payment), EmptyState,
  LoadingShimmer, ConflictModal, TagChips.
- **Dark mode:** full Material 3 dark scheme; toggle System/Light/Dark (persists).

## 3. Responsiveness (must fit ALL mobile + tablet touch screens)
- **Breakpoints (dp width):** `compact <600` (phones) · `medium 600–839` (small tablets / large
  phones landscape) · `expanded ≥840` (tablets). A `ResponsiveLayout` widget switches between
  single-column (phone) and two-pane master-detail (tablet, e.g. list ←→ detail).
- Use `LayoutBuilder` + `MediaQuery`, **never fixed pixel widths**. `Flexible`/`Expanded`/`Wrap`,
  `FractionallySizedBox`, `AspectRatio`. Grids use `SliverGridDelegateWithMaxCrossAxisExtent`
  so cards reflow by available width.
- **Touch:** min target 48×48 dp; generous padding; swipe actions on cards (confirm/cancel).
- **Verify each screen at widths 320/360/411/600/768/1024 dp** (portrait + landscape) — this is
  a [`00_CLAUDE.md §4`](../../.claude/00_CLAUDE.md) gate. Safe areas + keyboard insets handled.
- Tablet uses two-pane (list + detail) for Bookings/Customers/Payments; phone uses push nav.

## 4. Animations (minimal, smooth — welcome → end)
- **Subtle only.** Page transitions: shared-axis / fade-through (`flutter_animate`). Splash: 2 s
  logo gradient reveal (Lottie/AnimatedContainer) → route by token validity. Lists: staggered
  fade-in. FAB: gentle scale. Status changes: cross-fade badges. Pull-to-refresh.
- Respect "reduce motion"; keep durations 150–300 ms; never block input. No heavy/janky effects.

## 5. Originality rules (do NOT copy AstroTalk)
- All screen layouts, copy, iconography, illustrations, colours, and naming are **newly
  authored**. No AstroTalk strings, assets, or screen clones. Treat AstroTalk only as a
  reference for *category expectations* (what an astrology app generally needs).
- **Logo creation (unique):** generate an original ASTRO-G mark — a stylised trident/"G"
  monogram inside a subtle zodiac ring, saffron→gold gradient on navy. Deliver as:
  `assets/logo/astrog_logo.svg` (master), PNG exports (mdpi→xxxhdpi), adaptive launcher icon
  (`flutter_launcher_icons`), and a monochrome variant for dark mode. Document the concept in
  the welcome module SPEC. Must be original artwork, not derived from any existing brand.

## 6. Core screens (13) — map to modules
Splash · Login · Dashboard · Calendar · Booking (list/detail/create) · Customer · Service mgmt ·
Analytics · Payment · Settings (branding/theme/language) · Assistant mgmt · Subscription ·
Announcements. Each is specified in its `docs/modules/<m>/SPEC.md`.

## 7. i18n
- Every visible string in `app_en.arb` + `app_ta.arb`. No hard-coded text. Date/number via
  `intl` with `Asia/Kolkata`. Language toggle switches UI **and** WhatsApp template language
  live (no restart) — [`14_BRANDING`](../modules/14_BRANDING/SPEC.md).

## 8. Frontend definition of done
Feature-first structure · Riverpod + GoRouter guards · Dio refresh works · responsive at all
listed widths · animations subtle & smooth · dark mode · full ta/en · original logo & assets ·
`flutter analyze` 0 issues · widget tests green.
