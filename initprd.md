# ZenMath Product Requirements and Specification

> **Status:** Initial MVP and Core Engine Overhaul Shipped (`v1.0.11`).

---

## Metadata

- **App Name:** ZenMath
- **Package ID:** `com.akashiverse.zenmath`
- **Target Platform:** Android (phone-first, arm64 release APK)
- **Runtime Connectivity:** 100% offline, zero network calls or backend services
- **Framework:** Flutter 3.44.0 (stable channel)
- **State Management:** Riverpod (`flutter_riverpod`)
- **Local Storage:** Isar 3.1 + SharedPreferences
- **Navigation:** GoRouter (`ShellRoute` + fullscreen practice/results routes)
- **Repository:** `https://github.com/0xOpCode/zenmath`

---

## Product Scope

ZenMath trains daily mental arithmetic and algebra speed on Android without ads, accounts, or internet dependencies. Users pick a topic, solve timed or untimed problem sets on a tactile custom numpad, and review accuracy trends and streak history stored locally on the device.

### Included Capabilities
- Structured daily practice across ten quantitative domains
- Progressive and adaptive difficulty modulation (`easy`, `medium`, `hard`)
- Session evaluation with mistake breakdown and response pace metrics
- Long-term progress tracking via streaks, heatmaps, and accuracy curves

### Non-Goals
- General-purpose calculator or step-by-step video tutor
- Online leaderboards, multiplayer lobbies, or cloud account sync
- Third-party analytics SDKs or ad networks

---

## Feature Checklist

### P0: Core Practice Loop (Shipped)
- [x] **Practice Arena:** Fullscreen focused drill view with custom numpad, pause state, timer, and operand-specific hints
- [x] **Core Arithmetic Topics:** Addition, Subtraction, Multiplication, and Division
- [x] **Difficulty Tiers:** Easy, Medium, and Hard pools per topic
- [x] **Score Evaluation:** Instant correctness feedback, auto-advance toggle, and per-question timing
- [x] **Study Desk Home:** Daily Challenge banner, streak summary, level progress, and topic curriculum index
- [x] **Session Results:** Accuracy ring, pace KPIs, earned XP, and expandable mistake ledger

### P1: Persistence and Analytics (Shipped)
- [x] **Local Database:** Typed Isar collections (`SessionScore`, `DailyProgress`, `TopicStats`) updated inside atomic write transactions
- [x] **Streak System:** Consecutive daily practice counter derived from local `DailyProgress` records
- [x] **Activity Heatmap:** 28-day consistency grid rendered with solid pigment stops
- [x] **Trend Charts:** 7-day, 30-day, and all-time accuracy curves via `fl_chart` plus per-topic mastery bars

### P2: Extended Curriculum and Progression (Shipped & Planned)
- [x] **Expanded Topics:** Fractions, Percentages, Decimals, Algebra (7 linear equation forms), Powers, and Mixed drills
- [x] **Timed Sprint:** 60-second mixed arithmetic challenge
- [x] **Daily Challenge:** Deterministic date-seeded daily set with once-per-day bonus XP
- [x] **Stateful Session Engine:** Zero duplicate prompts, commutative mirror filtering (`a + b` vs `b + a`), answer-diversity spacing, and adaptive streak modulation
- [x] **XP and Leveling Model:** Difficulty/topic multipliers, accuracy/streak/pace bonuses, anti-spam floor, and polynomial leveling (`500 * L + 150 * (L - 1)^2`)
- [ ] **Custom Practice Builder:** User-defined topic mixes, custom operand bounds, and configurable timers
- [ ] **Achievement Milestones:** Local milestone badges and shareable summary card export

---

## Shipped Engineering Specifications

### Design System (`docs/DESIGN_SYSTEM.md`)
- **Palette:** Warm Paper light mode (`#FAF9F5` canvas, `#F0EEE6` surface, `#141413` ink, `#D97757` terracotta accent) and Warm Charcoal dark mode (`#141413` canvas, `#1C1B19` surface, `#FAF9F5` paper text)
- **Typography:** Bundled static TTF files for `Newsreader` (display/numerals), `Plus Jakarta Sans` (UI/body), and `JetBrains Mono` (eyebrows/metadata) with tabular figures enabled on all numeric readouts
- **Surface Discipline:** `1px` warm borders, zero card drop shadows, zero frosted blur layers, and reduced-motion support

### Core Algorithms (`docs/ARCHITECTURE.md`)
- **`QuestionSessionEngine`:** Maintains per-session prompt history, prevents back-to-back repeated answers, enforces `>= 6` question spacing for repeated answers in runs longer than 15 questions, ramps difficulty across a 20% warm-up / 60% core / 20% stretch curve, and adapts live after 3 fast correct answers or 2 consecutive misses.
- **`XpCalculator`:** Computes identical session XP in `ProgressService.saveSession` and `ResultsScreen`, scaling by difficulty (`1.0x` / `1.5x` / `2.2x`), topic complexity (`1.0x` to `1.25x`), accuracy tiers (`+15%` / `+30%`), best streak, and pace.
