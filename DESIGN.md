# Wall o' Pay Design System & Brand Identity — Misty Pine (`v3.11.x`)

**Product:** Wall o' Pay
**Positioning:** Calm, Offline-First Personal Finance & Cashflow Sanctuary
**Tagline:** *Clearer cashflow, calmer days.*
**Theme:** Unified **Misty Pine — Hybrid Mix** system (medium-dark pine header canopy, smoked-glass hero, and floating dock paired with shaded river-mist reading surfaces) across Flutter (Android/iOS/Desktop) and Web (`docs/`).

---

## 1. Brand Identity: Calm Personal Finance Sanctuary

Wall o' Pay is built to make everyday money tracking feel grounded, clear, and stress-free—never loud, neon, or overwhelming.

- **Quiet & Grounded Finance:** Numbers, budgets, and cashflow signals take center stage. Decorative colors stay restrained so semantic financial cues (income, expense, warning, transfer) are immediately readable without eye fatigue.
- **Hybrid Balance (No Pitch-Black Gloom, No Harsh White Glare):** Instead of extreme high-glare white or murky near-black, Wall o' Pay's signature **Misty Pine Hybrid Mix** anchors focal navigation and balance summaries in calm medium-dark pine (`#21343F`) while keeping dense transaction lists, forms, and analytics on shaded river-mist surfaces (`#C0CFD4` / `#CDDADE`).
- **Four Brand Pillars:**
  1. **Clarity Without Noise** — Tabular numerals, clean hierarchy, and calibrated muted-pastel semantic colors that pass WCAG AA.
  2. **Offline-First & Private by Default** — Local Drift SQLite database as the primary source of truth, with optional Firebase Cloud Sync and biometric app lock.
  3. **Misty Pine Nature Palette** — Inspired by alpine pine canopy, eucalyptus mist, and cool river stone—replacing the older high-saturation neon palette.
  4. **Layout Continuity** — Visual refinement focuses strictly on theme tokens, surface depth, and atmospheric polish without disrupting familiar screen layouts or user workflows.

---

## 2. Visual Direction & Craft Principles

- **Character:** Calm, crisp, botanical-modern, and balanced—cool pine twilight at the top and dock, shaded river-mist stone in the reading area.
- **Selective Smoked Glassmorphism:** Translucent smoked-pine glass with directional `1px` specular rim highlights is reserved strictly for focal spotlight cards (Hero Balance Card, Featured Spotlight) and floating navigation chrome. Dense transaction lists, forms, budgets, and settings stay on solid high-readability surfaces.
- **Balanced Two-Zone Contrast (Hybrid Mix):**
  - *Dark Anchor Zone:* Atmospheric Header Canopy (`#21343F`), Hero Balance Card (`#254451` → `#19303A`), and Floating Bottom Dock (`rgba(31, 50, 61, 0.92)`) with luminous eucalyptus-mist highlights (`#96ECE6`).
  - *Shaded Light Reading Zone:* Shaded river-mist canvas (`#C0CFD4`), soft stone cards (`#CDDADE`), and deep pine ink (`#13242C`)—zero pure `#FFFFFF` glare.
- **Minimalist Controls:** Keep one clear primary CTA per area (Deep Eucalyptus `#155B58`). Avoid competing neon accents and rainbow icon tiles; category icons sit on quiet tonal containers so transaction amounts stand out first.
- **Lightweight GPU-Composited Motion (Flutter):** Avoid per-card `BackdropFilter` inside scrollable lists. Transitions and press feedback stay fast and subtle (`180–260ms`, `Curves.easeOutCubic`) and respect `MediaQuery.disableAnimationsOf`.
- **Web Accessibility (`docs/`):** Respect `@supports not (backdrop-filter)`, `@media (prefers-reduced-transparency: reduce)`, `@media (prefers-reduced-motion: reduce)`, and `@media (forced-colors: active)`.

---

## 3. Color Tokens (WCAG AA Verified — Misty Pine Hybrid Mix)

Synchronized with `lib/core/theme.dart` (`AppColors` & `AppThemeColors.mistyPineHybrid`). All legacy Vice City / Botanical aliases have been retired in favor of canonical `misty*` tokens.

| Role | Token (`AppThemeColors`) | Hex | Usage |
| --- | --- | --- | --- |
| Header canopy top | `headerCanopyTop` | `#1C2D37` | Atmospheric top header gradient start |
| Header canopy bottom | `headerCanopyBottom` | `#243946` | Atmospheric top header gradient end |
| Hero card start | `accentHeroStart` | `#254451` | Smoked-glass hero balance card start |
| Hero card end | `accentHeroEnd` | `#19303A` | Smoked-glass hero balance card end |
| Floating dock glass | `glassSurface` (dock) | `#EB1F323D` | Translucent pine dock (`92%` opacity) |
| Shaded river-mist canvas | `bg` | `#C0CFD4` | Main scrollable body canvas (zero glare) |
| Soft stone card surface | `cardSurface` | `#CDDADE` | Solid cards, transaction rows, forms |
| Recessed mist container | `surfaceContainer` | `#B4C5CA` | Input fields, progress tracks, chips |
| Structural hairline border | `borderOutline` | `#9BB1B8` | Quiet dividers and card outlines |
| Deep pine ink | `textPrimary` | `#13242C` | Primary body & amount typography |
| Muted slate-pine text | `textMuted` | `#364F5B` | Secondary captions & timestamps (`6.05:1`) |
| Primary Eucalyptus CTA | `primary` | `#155B58` | Primary buttons, active switches, FAB (`5.50:1`) |
| Text on Primary CTA | `onPrimary` | `#E7F2F3` | Soft mist ink on primary buttons (`6.89:1`) |
| Secondary Alpine Blue | `accentSecondary` | `#204C74` | Secondary highlights & links (`6.25:1`) |
| Calibrated Income | `income` | `#125A48` | Positive cashflow on shaded light cards (`5.69:1`) |
| Calibrated Expense | `expense` | `#8B353E` | Negative cashflow on shaded light cards (`5.48:1`) |
| Calibrated Warning | `warning` | `#744D12` | Budget alerts & thresholds (`5.22:1`) |
| Calibrated Transfer | `transfer` | `#155464` | Inter-wallet transfers (`5.91:1`) |
| Hero Income highlight | `onHeroIncome` | `#7CE4C5` | Income readout inside dark Hero Card |
| Hero Expense highlight | `onHeroExpense` | `#F3A3A7` | Expense readout inside dark Hero Card |

---

## 4. Typography & Geometry

- **Font Pairing:** **Outfit** (`GoogleFonts.outfitTextTheme`) for display headings and balance readouts, paired with **Inter** (`GoogleFonts.interTextTheme`) for body copy, lists, and labels (with **JetBrains Mono** on web metadata).
- **Tabular Numerals:** `FontFeature.tabularFigures()` is applied globally across the `TextTheme` so currency figures align cleanly across lists, budgets, and charts.
- **Spacing Scale:** `4, 8, 12, 16, 20, 24, 32` px.
- **Corner Radii:** `chip: 10`, `inner: 16`, `card: 22`, `modal: 28`, `pill: 999`.
- **Icons:** Clean outline iconography via `phosphor_glyphs` (`16–20` px uniform visual weight).

---

## 5. Final Visual Asset Suite (Completed in `v3.11.x`)

- **Logo & App Icon:** Unified brand mark (`assets/images/logo.png`) paired with transparent RGBA Android Home Screen launcher icons (`mipmap-*/ic_launcher.png`, matching the clean floating aesthetic with `#12232B` iOS background).
- **Vault Lock — Misty Pine Splash Screen:** Silent `1050ms` intro pairing the 3-layer converging emblem (`assets/images/splash/logo_*.png`) and 9-glyph kinetic wordmark (`Wall o’ Pay`, `assets/images/splash/glyph_*.png`) over a seamless dark-pine `#12232B` footer and Android 12+ native splash handoff.
- **Mascot Set (Wendy):** Streamlined to **10 focused expression portraits** (`assets/new_asset/expression/expression_01.png`–`expression_10.png`) for onboarding, empty states, feedback toasts, and brand identity cards.
- **Atmospheric Backgrounds & Audio:** Low-noise Misty Pine backgrounds (`assets/images/misty_pine_vertical_bg.jpg`, `assets/images/misty_pine_hero_bg.jpg`) and the studio-synthesized **Mint Tap** (`G5 → D6`) Android notification chime (`android/app/src/main/res/raw/mint_tap.wav`).

---

## 6. Offline-First & Compatibility Guarantees

- Drift SQLite schema, local transactions/wallets/budgets, Firebase Cloud Sync, biometric lock, PDF/CSV exports, and bilingual (`ID`/`EN`) localization remain 100% unchanged and backward-compatible.
- `AppPrefs.themeMode` remains persisted in local preferences and JSON backup schemas for seamless cloud/backup compatibility while rendering the unified Misty Pine — Hybrid Mix theme.
