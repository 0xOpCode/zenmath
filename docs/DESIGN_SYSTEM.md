# ZenMath Design System: Warm Editorial Ink

> **Single Source of Truth** for ZenMath's UI, typography, color tokens, motion, and component behavior.
> Editorial ink and warm paper design system for an offline-first Android Flutter mathematics practice app.

---

## 0. The Taste in One Line

Warm paper, earthy ink, editorial restraint. Every screen should read like a well-set mathematical monograph or literary journal, never a gamified SaaS dashboard or kiddie flashcard app. Zero cold neutrals, zero glassmorphism, zero drop shadows, zero urgency.

---

## 1. Visual Atmosphere & Calibration

- **Density:** Editorial Balanced (generous vertical breathing room between sections; compact, tactile controls inside the Practice Arena).
- **Layout Rhythm:** Asymmetric left-aligned editorial headings with wide margins; alternate `--bg` and `--surface` zones; one deliberate dark ink band (`#141413` in light mode, `#262522` elevated ink card in dark mode) for the featured Timed/Daily Practice callout.
- **Motion:** Quiet, confident, ease-out settle (`cubic-bezier(0.16, 1, 0.3, 1)`). Zero bounce, zero elastic springs, zero spinning loaders.

---

## 2. Color System (Warm Paper & Earthy Ink)

Every neutral carries a subtle yellow-brown or olive undertone. Pure `#FFFFFF`, `#000000` (outside deliberate dark bands), and cold slate/blue-grays (`#F5F7FA`, `#0A0A0F`, `#111827`, `#9CA3AF`) are strictly banned.

### 2.1 Light Mode ("Warm Paper" - Default Editorial Mode)

| Token (`ZenDesignTokens`) | Hex | Functional Role |
| :--- | :--- | :--- |
| `background` | `#FAF9F5` | Primary page canvas (use `#F5F4ED` for slightly warmer sections) |
| `surface` | `#F0EEE6` | Cards, panels, quiet elevated containers, bottom sheets |
| `surfaceVariant` | `#EBDBBC` | Manilla/kraft accent blocks, active chips, keyboard keys on press |
| `surfaceBright` | `#E3DACC` | Hover/pressed state fill on `--surface`, active outline fill |
| `border` | `#E8E6DC` | All 1px structural rules, card borders, and section dividers |
| `borderStrong` | `#D8CFC0` | Active borders, focus outlines, selected tab rules |
| `textPrimary` | `#141413` | Headings, primary body, display math numbers |
| `textSoft` | `#3D3D3A` | Secondary body prose, question subtext |
| `textSecondary` | `#5E5D59` | Captions, mono eyebrows, metadata (WCAG AA ~6.2:1 on `#FAF9F5`) |
| `textTertiary` | `#87867F` | Decorative rules & large (>=18px/600) muted markers only (never small body text) |
| `primary` (Accent) | `#D97757` | Terracotta: active indicators, 2px progress line, primary focus ring, key highlights |
| `primaryDeep` | `#C96442` | Pressed terracotta state |
| `primarySubtle` | `#D97757` @ 12% | Subtle terracotta tint for focus rings & active pills |
| `bandBackground` | `#141413` | Full-bleed dark editorial band (Paired with `#FAF9F5` cream ink) |
| `bandText` | `#FAF9F5` | Cream ink inside dark band cards |
| `navBarSurface` | `#FAF9F5` | Solid warm paper nav bar with 1px `#E8E6DC` border (zero blur) |

### 2.2 Dark Mode ("Warm Charcoal Study" - Inverted Warm Neutrals)

Never use cold navy (`#0A0A0F`, `#14141F`) or zinc-blue grays. Dark mode shifts the same warm paper/ink system into warm lamp-lit charcoal:

| Token (`ZenDesignTokens`) | Hex | Functional Role |
| :--- | :--- | :--- |
| `background` | `#141413` | Primary page canvas (warm charcoal ink) |
| `surface` | `#1C1B19` | Cards, panels, quiet sections, bottom sheets |
| `surfaceVariant` | `#252420` | Secondary surfaces, numpad keys, segmented track |
| `surfaceBright` | `#302E29` | Pressed surface states, kraft-dark highlights |
| `border` | `#2B2A26` | All 1px warm dividers and card outlines |
| `borderStrong` | `#3D3B35` | Focused borders, selected controls |
| `textPrimary` | `#FAF9F5` | Warm paper headings and display numerals |
| `textSoft` | `#D6D4CC` | Secondary prose |
| `textSecondary` | `#9E9C94` | Captions, mono eyebrows, metadata |
| `textTertiary` | `#6E6C65` | Decorative dividers / large muted glyphs only |
| `primary` (Accent) | `#D97757` | Terracotta highlight (consistent across modes) |
| `primaryDeep` | `#E38A6D` | Pressed/highlight terracotta on dark surfaces |
| `primarySubtle` | `#D97757` @ 16% | Focus ring / subtle highlight tint |
| `bandBackground` | `#F0EEE6` | Inverted editorial band (Warm Paper card on Charcoal canvas) |
| `bandText` | `#141413` | Ink text inside inverted editorial band |
| `navBarSurface` | `#141413` | Solid warm charcoal nav bar with 1px `#2B2A26` border |

### 2.3 Editorial Secondary & Semantic Accents

Use strictly for charts, topic dots, session accuracy classification, and inline feedback. Never as full-card backgrounds, and never two competing accents in a single component.

| Role | Light Hex | Dark Hex | Usage |
| :--- | :--- | :--- | :--- |
| **Olive** (`success`) | `#5E7245` | `#788C5D` | Correct answer underline/tint, >=80% accuracy, positive chart line |
| **Fig** (`error`) | `#B24F70` | `#C46686` | Incorrect answer feedback, <50% accuracy, error state (never neon red) |
| **Sky** (`chartSecondary`) | `#5683B2` | `#6A9BCC` | Secondary chart series, speed/time curve |
| **Cactus** (`cactus`) | `#9DB8AF` | `#BCD1CA` | Subtle milestone markers |
| **Heather** (`heather`) | `#B4B3C8` | `#CBCADB` | Secondary topic dot |

### 2.4 Contrast & Discipline Rules

1. **5% Terracotta Budget:** Terracotta (`#D97757`) is a scalpel, not a wash. Never fill large cards or screen backgrounds with terracotta.
2. **Never put `#141413` dark ink on `#D97757` terracotta.** For dark-ink CTAs, use `#141413` fill with `#FAF9F5` cream text (light mode) or `#FAF9F5` fill with `#141413` ink text (dark mode), and let terracotta live as borders, 2px progress rules, or active dots.
3. **Body copy floor:** `#5E5D59` on `#FAF9F5` (~6.2:1). Never use `#87867F` for body text or small labels.

---

## 3. Typography (Serif for Soul, Sans for Utility, Mono for Cataloguing)

Use bundled static TTF fonts in `assets/fonts/` (zero runtime network fetching, 100% offline) with three intentional families:

| Role | Font Family | Weight(s) | Tracking & Leading | Usage |
| :--- | :--- | :--- | :--- | :--- |
| **Display / Headlines / Big Numbers** | `Newsreader` | `FontWeight.w500` ONLY (never 700+ bold) | `height: 1.10-1.15` for display; `1.25-1.30` for section heads; `-0.02em` above `40px` | Screen titles, editorial greetings, large equation numerals, Results %, KPI figures (with `FontFeature.tabularFigures()`) |
| **UI / Nav / Buttons / Body** | `Plus Jakarta Sans` | `w400` (body), `w500` (buttons, nav, card titles) | `height: 1.55-1.65` for body; `0` tracking | Settings items, descriptions, buttons, segmented controls, numpad labels |
| **Eyebrows / Labels / Timestamps / Meta** | `JetBrains Mono` | `w500` | Uppercase, `letterSpacing: 0.08 * fontSize`, `11.5px-12.5px`, `textSecondary` | Section eyebrows (`TODAY'S PRACTICE`, `ACCURACY TREND`), timestamps, difficulty tags, XP readouts |

### Typographic Rules

1. **No Bold Serif Headlines:** Headlines use `Newsreader` at `w500` (medium). Hierarchy comes from scale, serif-vs-sans contrast, and leading, never heavy bold weights.
2. **Tabular Figures Everywhere Numbers Appear:** Enable `fontFeatures: [FontFeature.tabularFigures()]` on practice expressions, timers, stats KPIs, XP counters, and history scores so numerals never jitter during transitions.
3. **Max 3 Type Sizes per Viewport Section:** Keep each visual zone disciplined (e.g., mono eyebrow + serif headline + sans body).
4. **Signature Eyebrow Move:** Catalog sections with a mono uppercase eyebrow (`PRACTICE TOPICS`, `SESSION LOG`, `PREFERENCES`) above a `Newsreader` `w500` title with `16px` gap between headline and body.

### Mobile Type Scale (`ZenTypography`)

| Style Key | Family | Size | Weight | Height | Tracking |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `displayHero` | `Newsreader` | `60px` | `w500` | `1.08` | `-1.2` (`-0.02em`) |
| `displayLarge` | `Newsreader` | `44px` | `w500` | `1.12` | `-0.88` (`-0.02em`) |
| `displayMedium` | `Newsreader` | `32px` | `w500` | `1.18` | `-0.48` |
| `headlineMedium` | `Newsreader` | `24px` | `w500` | `1.25` | `-0.24` |
| `titleLarge` | `Newsreader` | `20px` | `w500` | `1.28` | `-0.1` |
| `titleMedium` | `Plus Jakarta Sans` | `16px` | `w500` | `1.35` | `0.0` |
| `bodyLarge` | `Plus Jakarta Sans` | `16px` | `w400` | `1.60` | `0.0` |
| `bodyMedium` | `Plus Jakarta Sans` | `14px` | `w400` | `1.55` | `0.0` |
| `labelLarge` | `Plus Jakarta Sans` | `15px` | `w500` | `1.20` | `0.15` |
| `labelSmall` (Mono Eyebrow) | `JetBrains Mono` | `11.5px` | `w500` | `1.30` | `0.92` (`0.08em`) |

---

## 4. Space, Layout & Editorial Pacing

- **Base unit:** `4px`, rhythm in multiples of `8px` (`8, 16, 24, 32, 48, 64`).
- **Mobile screen horizontal margin:** `24px` (`ZenSpacing.xl`). Max reading/content width constrained to `640px` on tablets/foldables (`ConstrainedBox`).
- **Editorial Pacing:** Generous vertical air (`32px` to `48px` between major sections). Do not cram widgets edge-to-edge.
- **Break Symmetry Deliberately:** Avoid making every screen a uniform 2-column card grid. Pair an asymmetric split (e.g., `2/3` Daily Focus + `1/3` Streak Ledger, or full-bleed dark editorial band) with clean horizontal list rows separated by `1px` warm borders.
- **Bottom Clearance:** Reserve `104px + MediaQuery.paddingOf(context).bottom` at the bottom of scroll views inside `ShellRoute` so content never sits trapped beneath the floating pill navigation.

---

## 5. Shape & Elevation (Flat Rules, Zero Shadows, Zero Blur)

- **Radii Scale (`ZenRadii`):**
  - `8px` (`sm`): inputs, small mono tags, segmented inner chips, numpad keys (`12px` allowed for key comfort)
  - `16px` (`md`): standard cards (`ZenCard`), list containers, feature panels
  - `24px` (`lg`): large editorial bands, bottom sheet top corners (`BorderRadius.vertical(top: Radius.circular(24))`)
  - `999px` (`full`): pill buttons, floating bottom nav capsule, segmented control outer shell
  - **Rule:** Never use radius below `8px` anywhere in UI chrome.
- **Elevation = 1px Warm Border:**
  - Cards have **zero `BoxShadow`**. Depth comes from surface contrast (`#F0EEE6` on `#FAF9F5`) + `1px solid border` (`#E8E6DC`).
  - Pressed/focused state transitions border to `borderStrong` or `primary` (`#D97757`), with an optional subtle `3px` ring at `12%` opacity (`#D97757`) on focused interactive elements.
  - **Only 1 micro-shadow permitted in the entire app:** optional `BoxShadow(color: Color(0x0A141413), blurRadius: 2, offset: Offset(0, 1))` on the floating pill nav bar. Nothing else gets a shadow.
- **No Blur:** Remove `BackdropFilter` from `ZenBottomNav` and `ZenBottomSheet`. Use crisp solid warm paper (`#FAF9F5` / `#F0EEE6`) or warm charcoal (`#141413` / `#1C1B19`) with `1px` borders.

---

## 6. Component Specifications

### 6.1 Primary & Secondary Buttons (`ZenButton`)
- **Primary:** `--ink` (`#141413`) fill with `--bg` (`#FAF9F5`) cream text in light mode (inverted `#FAF9F5` fill with `#141413` ink text in dark mode). Pill radius (`999px`), height `52px`, `Plus Jakarta Sans` `15px` `w500`. Pressed: lighten/darken 8% + `scale(0.985)`, `200ms`.
- **Secondary:** Transparent background, `1px solid borderStrong`, `textPrimary` label, pill radius. Pressed: `surface` fill + border transitions to `primary` (`#D97757`).
- **Ghost / Text Link:** No border, `primary` (`#D97757`) text with a `1px` underline at `30%` opacity (rising to `100%` on press). Never blue, never bold.

### 6.2 Cards (`ZenCard`)
- Fill: `surface` (`#F0EEE6` light / `#1C1B19` dark).
- Border: `1px solid border` (`#E8E6DC` light / `#2B2A26` dark).
- Radius: `16px`. Padding: `20px` to `24px`.
- Shadow: `[]` (none).
- Press state: subtle `translateY(-1px)` or `scale(0.985)` + border transitions to `borderStrong` over `200ms`.

### 6.3 Floating Pill Bottom Navigation (`ZenBottomNav`)
- Solid `navBarSurface` fill (`#FAF9F5` light / `#141413` dark), `1px solid border`, pill radius (`999px`), optional `0 1px 2px rgba(20,20,19,0.04)` micro-shadow. **Zero `BackdropFilter`**.
- 3 tabs (`Play`, `History`, `Stats`) with clean line/outline icons, `12px` `Plus Jakarta Sans` `w500` labels, and a sliding warm pill indicator under the active tab.
- Route transitions: when pushing fullscreen routes (`/practice`, `/results`), shell hides smoothly with `250ms` ease-out.

### 6.8 Custom Editorial Controls (`ZenSwitch`, `ZenChipRow`, `ZenToast`)
- **`ZenSwitch`:** Custom pill toggle (`46px x 26px`) with `surfaceVariant` inactive track, `primary` active track, and `ZenHaptics.light()` tactile feedback. Replaces Material `Switch`.
- **`ZenChipRow<T>`:** Horizontal wrap of `1px`-bordered pill chips (`surface` inactive, `bandBackground` / `bandText` active) for discrete numeric choices like Questions per Session (`10`, `15`, `20`) and Daily Goal (`10 Q`, `20 Q`, `30 Q`, `50 Q`). Replaces Material `DropdownButton`.
- **`ZenToast`:** Floating editorial notification pill (`bandBackground` fill, `bandText` label, `1px` `borderStrong`) anchored above the bottom safe area, auto-dismissing after `2200ms`. Replaces Material `SnackBar`.

### 6.9 Curriculum Index Homepage & Solid Heatmap
- **Curriculum Index:** Home screen pairs the dark editorial band for Daily Practice with a clean `1px`-ruled Curriculum Index list of topics.
- **Consistency Heatmap:** 28-day grid with `M T W T F S S` mono weekday headers and 5 solid, opaque warm pigment stops (zero alpha blending):
  - Light mode: `#EAE7DC` (0), `#EFD2C3` (1..9), `#E5A98E` (10..19), `#D97757` (20..34), `#B45232` (>= 35).
  - Dark mode: `#22211D` (0), `#4A2D23` (1..9), `#7C4432` (10..19), `#C96442` (20..34), `#E38A6D` (>= 35).

### 6.4 Bottom Sheets (`ZenBottomSheet`)
- Solid `surface` (`#F0EEE6` / `#1C1B19`), top radius `24px`, `1px` top/side border (`border`), barrier scrim `#141413` at `35%` opacity (zero `BackdropFilter` blur).
- Drag handle: `36px x 3px`, `borderStrong`, pill radius.

### 6.5 Progress Indicators & Loaders
- **Spinning `CircularProgressIndicator` is BANNED.**
- Loading & question progress use a **2px terracotta linear rule** (`ZenProgressLine`) animated smoothly with `cubic-bezier(0.16, 1, 0.3, 1)`, or warm-paper editorial skeleton blocks (`ZenSkeleton` using `surface` -> `surfaceBright` subtle pulse without cold shimmer).
- **Streak / Accuracy Meter (`ZenProgressRing`):** Thin crisp `4px` to `6px` stroke arc in flat `primary` or semantic Olive/Fig (NO `SweepGradient`), animated over `350ms` `easeOutEditorial`, paired with large tabular `Newsreader` figures inside.

### 6.6 Numpad (`ZenNumPad`)
- Tactile paper-key feel: `surface` fill on `background` canvas (or `surfaceVariant` on `surface`), `1px solid border`, `12px` radius, `Plus Jakarta Sans` `22px` `w500` tabular numerals.
- Pressed: fill shifts to `surfaceVariant`, border shifts to `borderStrong`, `scale(0.97)` over `120ms`, light haptic tap.
- Includes `DEL` (outline backspace icon, `textSecondary`) and optional `-` / `.` or `NEXT/SKIP` action slot for expanded math topics (negative integers, decimal input).

### 6.7 Editorial Tables & Topic Rows
- No zebra striping. Separate rows using `1px solid border` hairline rules only (`Divider(height: 1, thickness: 1, color: tokens.border)`).
- Mono uppercase column/section headers (`JetBrains Mono` `11.5px`), `Newsreader` tabular numerals for scores and percentages.

---

## 7. Motion & Reduced Motion

- **Single Curve:** `Cubic(0.16, 1.0, 0.3, 1.0)` (`ZenAnimations.easeOutEditorial`) everywhere. Never linear for UI, never bouncy/elastic, never `ease-in`.
- **Durations:**
  - Press / hover / border shift: `160ms - 200ms`
  - Entrances / sheets / route transitions: `250ms - 300ms`
  - Staggered reveal / chart / ring settle: `350ms - 400ms` max (never exceed `450ms`).
- **Allowed Motion:**
  - Staggered entrance (`35ms` per item, `8px` vertical rise + `opacity 0 -> 1`)
  - Subtle `1px - 2px` press lift/settle + border tint transition
  - Crisp `2px` terracotta progress line advance
  - Subtle damped horizontal shake on wrong answer (`±8px`, `300ms`)
- **Banned Motion:**
  - Bouncy springs, overshoots, parallax, spinning loaders, pulsing neon glows, `scale(0)` entrances (start from `scale(0.96)` + `opacity: 0`), durations > `500ms`.
- **Reduced Motion Mandate:** Honor BOTH `MediaQuery.disableAnimationsOf(context)` AND `settingsProvider.animationsEnabled`. When disabled, skip all position/scale transforms and use `0ms` or `150ms` opacity-only fades.

---

## 8. Screen-by-Screen Editorial Blueprint

1. **Splash (`/splash`):** Warm paper canvas (`#FAF9F5` / `#141413`), centered editorial serif monogram (`Z` inside a `1px` bordered warm circle or typographic lockup) + `Newsreader` title + mono subtitle `MENTAL ARITHMETIC STUDIO`. Settles in `350ms`, navigates in `900ms`. Zero glow shadows.
2. **Play (`/play`):**
   - Top app bar: Transparent, left-aligned `Newsreader` wordmark + mono date/edition eyebrow (`ISSUE NO.` or day streak meta), right-aligned minimal settings gear.
   - Editorial asymmetric KPI row: Left `2/3` card (`Day Streak` & Daily Goal meter with `2px` terracotta line, zero fire emoji); Right `1/3` card (`Level` & XP in tabular `Newsreader`).
   - Full-bleed dark editorial band (`#141413` light / `#F0EEE6` dark): **Daily Challenge / 60s Mixed Sprint** card with cream serif headline, mono metadata (`60S · MIXED · 1 QUESTION/CARD`), and crisp arrow CTA.
   - **Practice Topics:** Asymmetric or refined 2-column editorial grid + `1px` bordered topic tiles (`+`, `−`, `×`, `÷`, `%`, `⅟`, `.`, `x`, plus new `x²` Powers/Roots & `12×` Speed Tables) with mono topic code (`01`..`10`) and per-topic accuracy micro-indicator.
3. **Practice Arena (`/practice`):**
   - Fullscreen warm paper canvas. Top `2px` terracotta progress line across safe-area top.
   - Minimal header: `Close` icon left, mono pill (`03 / 10` or `42S` + tabular score tally) centered, optional pause/hint icon right.
   - Center stage: Generous air. Topic mono eyebrow (`MULTIPLICATION · MEDIUM`), massive `Newsreader` `w500` tabular expression (`56–64px`), and clean horizontal answer underline (`1px` default -> `2px` Olive on correct / Fig on wrong, with brief correction reveal when wrong).
   - Bottom: Crisp `1px`-bordered paper `ZenNumPad`.
4. **Results (`/results`):**
   - Warm editorial report card. Mono eyebrow (`SESSION COMPLETE · MULTIPLICATION`), `Newsreader` `w500` `44px` tabular accuracy (`90%`), thin flat `ZenProgressRing`, 3-column hairline-ruled summary row (`Score`, `Avg Pace`, `XP Earned`), expandable **Mistake & Question Ledger** (1px ruled table showing missed questions, your answer vs correct answer), and bottom actions (`Practice Again` primary ink pill + `Back to Desk` secondary outline pill).
5. **History (`/history`):**
   - Filter bar (`All`, `Timed`, `Daily`, or Topic filter chips with `--surface-2` at `40%`).
   - Date-grouped `1px`-ruled editorial session ledger (instead of noisy rounded bubbles), showing topic glyph, mono difficulty/timestamp/duration, and right-aligned tabular `Newsreader` accuracy.
   - Composed empty state with geometric ink illustration (`CustomPainter`) + CTA button.
6. **Stats (`/stats`):**
   - Timeframe segmented pill (`7 Days`, `30 Days`, `All Time`).
   - **Practice Consistency Heatmap** (last 12 weeks / 28 days warm terracotta intensity squares on `--surface` with `1px` borders).
   - **Accuracy & Pace Chart** (`fl_chart` using Olive `#5E7245`/`#788C5D` line + subtle Sky `#6A9BCC` secondary curve, clean `1px` `#E8E6DC` horizontal rules, zero neon gradients).
   - **2x2 Asymmetric KPI Ledger** (`Sessions`, `Avg Accuracy`, `Best Streak`, `Avg Speed`).
   - **Topic Mastery Breakdown** (sourced from Isar `TopicStats` + `SessionScore`, `1px` ruled list with `2px` terracotta/olive bars).
7. **Settings (`/settings`):**
   - Mono uppercase section eyebrows (`APPEARANCE`, `PRACTICE DEFAULTS`, `ACCESSIBILITY & FEEDBACK`, `DATA & ABOUT`).
   - Single-column `surface` panels with `1px` internal hairline dividers (`border`), custom warm-ink toggles (Terracotta track/thumb), segmented difficulty/question-count/daily-goal selectors, haptic + subtle sound toggle, reduced-motion toggle, and a calm two-step local data reset action.
   - Clean footer (`ZenMath · Offline Edition · v1.1.0`) with **zero emojis**.

---

## 9. Hard Bans (Reject Immediately If Found)

1. Pure `#FFFFFF` or `#000000` backgrounds (except `#141413` deliberate dark editorial band), or any cold gray/slate/navy (`#F5F7FA`, `#0A0A0F`, `#111827`, `#9CA3AF`).
2. `BoxShadow` drop shadows on cards, buttons, sheets, or modals (only the single subtle 1px-2px floating nav micro-shadow is permitted).
3. `BackdropFilter` / glassmorphism / frosted blurs anywhere.
4. `LinearGradient` / `SweepGradient` / neon glows / gradient text.
5. `FontWeight.bold` (`w700`–`w900`) on `Newsreader` serif headlines.
6. Any emoji (`🔥`, `❤️`, `🎯`, etc.) or exclamation marks (`!`) in UI copy.
7. Spinning `CircularProgressIndicator` anywhere (use `2px` terracotta line or editorial skeleton).
8. Border radii smaller than `8px`.
9. Em dashes (Unicode U+2014) in UI copy or documentation.
10. Marketing cliché copy ("Elevate", "Seamless", "Unleash", "Game-changer", "Next-Gen").
