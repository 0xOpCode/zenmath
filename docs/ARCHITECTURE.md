# ZenMath Architecture

ZenMath is an offline-first Android application built with Flutter, Riverpod, GoRouter, and Isar. Every question, timer, streak calculation, XP progression curve, and analytics query executes locally on the device.

## Layer Structure

```text
lib/
├── core/
│   ├── models/
│   │   ├── question_item.dart            # Topic generators, QuestionItem, SessionQuestionResult
│   │   ├── question_session_engine.dart    # Stateful session engine with diversity and adaptive difficulty
│   │   └── xp_calculator.dart            # Pure-Dart XP scaling and polynomial level progression
│   ├── theme/
│   │   ├── app_theme.dart                # Light and dark ThemeData bindings
│   │   ├── zen_colors.dart               # Warm Paper and Warm Charcoal palettes
│   │   ├── zen_design_tokens.dart        # ThemeExtension token contract
│   │   ├── zen_spacing.dart              # 4px base grid and border radii
│   │   └── zen_typography.dart           # Bundled Newsreader, Plus Jakarta Sans, JetBrains Mono styles
│   ├── utils/
│   │   ├── animations.dart               # Editorial ease-out curves and reduced-motion helpers
│   │   └── haptics.dart                  # Tactile feedback wrappers
│   └── widgets/                          # Custom zero-shadow, 1px-bordered UI primitives
├── data/
│   ├── models/
│   │   ├── daily_progress.dart           # Per-day question count, accuracy, and XP (unique date index)
│   │   ├── session_score.dart            # Completed session metadata
│   │   └── topic_stats.dart              # Cumulative accuracy per topic (unique topic index)
│   └── isar_service.dart                 # Embedded Isar database lifecycle
├── features/
│   ├── history/                          # Date-grouped session ledger and mode filters
│   ├── play/                             # Study desk, daily challenge banner, and curriculum index
│   ├── practice/                         # Fullscreen arithmetic arena, numpad, timer, and adaptive flow
│   ├── results/                          # Accuracy ring, XP breakdown, and mistake review table
│   ├── settings/                         # Theme, practice defaults, haptics, reduced motion, reset
│   ├── splash/                           # Launch monogram and route handoff
│   └── stats/                            # Activity heatmap, fl_chart trends, and topic mastery bars
├── providers/
│   ├── db_provider.dart                  # Singleton IsarService provider
│   ├── progress_provider.dart            # Session persistence, XP/level, mastery, and chart queries
│   ├── settings_provider.dart            # SharedPreferences-backed user preferences
│   ├── streak_provider.dart              # Consecutive daily practice streak calculation
│   └── theme_provider.dart               # Light/dark/system mode persistence
└── main.dart                             # App root and GoRouter configuration
```

## Core Engines

### 1. Stateful Question Session Engine (`QuestionSessionEngine`)

`PracticeScreen` queries `QuestionSessionEngine.nextAdaptiveQuestion` across standard and timed sessions, while `QuestionGenerator.generateDailyChallenge` uses a date-seeded engine instance so daily challenges follow the same rules.

- **Uniqueness and Commutative Filtering:** Canonical prompt keys deduplicate identical expressions and commutative mirrors (`a + b` matches `b + a`; `a * b` matches `b * a`).
- **Answer-Diversity Guard:** Prevents consecutive identical answers, limits each answer to once per session when `count <= 15`, and spaces repeated answers by at least 6 questions in longer timed runs.
- **Intra-Session Curve:** Allocates the opening 20% to warm-up problems, the middle 60% to core mental-math patterns (complements, compensation, distributive splits), and the closing 20% to stretch problems.
- **Live Adaptive Modulation:** Three consecutive fast correct answers raise the effective difficulty tier (`easy -> medium -> hard`), while two consecutive misses ease the tier (`hard -> medium -> easy`) without falling back to trivial `+ 0` or `* 1` expressions.
- **Topic Coverage:** Covers Addition, Subtraction, Multiplication, Division, Fractions, Percentages, Decimals, Algebra (7 linear forms including `x + a = b`, `x - a = b`, `a - x = b`, `ax = b`, `ax + b = c`, `ax - b = c`, `(x + a) / b = c`), Powers, and Mixed.

### 2. XP and Leveling Engine (`XpCalculator`)

`XpCalculator` runs as pure Dart with no Flutter dependencies, shared by `ProgressService.saveSession` (persistence) and `ResultsScreen` (fallback calculation).

- **Session XP Scaling:** Multiplies base question XP by difficulty (`1.0x` easy, `1.5x` medium, `2.2x` hard) and topic weight (`1.0x` basic arithmetic, `1.15x` Percentages/Decimals/Mixed, `1.20x` Fractions/Powers, `1.25x` Algebra).
- **Performance Bonuses:** Adds `+15%` for `>= 80%` accuracy, `+30%` for `100%` accuracy, a best-streak bonus starting at streak 3, a fast-pace bonus when average time per question stays under threshold with `>= 70%` accuracy, and a `+50 XP` daily bonus when first claimed that day.
- **Anti-Spam Floor:** Zero correct answers award `0 XP`. Sessions shorter than 3 questions omit accuracy, streak, pace, and daily bonuses.
- **Polynomial Level Curve:** Each level requires `xpForLevel(L) = 500 * L + 150 * (L - 1)^2` XP (`500` for Level 1, `1150` for Level 2, `2100` for Level 3).

### 3. Persistence and Navigation

- **Isar Collections:** `SessionScore`, `DailyProgress`, and `TopicStats` update inside a single write transaction when a session completes, returning the exact saved `xpEarned` integer to `PracticeScreen`, which forwards it through `GoRouter` `extra` state to `ResultsScreen`.
- **Bundled Typography:** `Newsreader`, `Plus Jakarta Sans`, and `JetBrains Mono` ship as static TTF files under `assets/fonts/` so rendering requires zero network access.
