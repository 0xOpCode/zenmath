# ZenMath Roadmap

## Shipped Releases

### Core Arithmetic and Offline Persistence (`v1.0.1` to `v1.0.7`)
- [x] Offline Isar database with `SessionScore`, `DailyProgress`, and `TopicStats` schemas
- [x] Ten math topics: Addition, Subtraction, Multiplication, Division, Fractions, Percentages, Decimals, Algebra, Powers, and Mixed
- [x] Standard, Timed (60s), and Daily Challenge modes with custom numpad and haptic feedback
- [x] Date-grouped History ledger, 28-day activity heatmap, `fl_chart` accuracy trends, and streak tracking

### Editorial Design System and Asset Bundling (`v1.0.8` to `v1.0.10`)
- [x] Warm Editorial Ink theme (`#FAF9F5` light paper and `#141413` dark charcoal) with custom zero-shadow controls
- [x] Bundled static TTF font families (`Newsreader`, `Plus Jakarta Sans`, `JetBrains Mono`)
- [x] Woven-knot launcher, adaptive, and splash icons
- [x] Signed `arm64` release APK pipeline via GitHub Actions

### Core Engine Overhaul (`v1.0.11`)
- [x] Stateful `QuestionSessionEngine` with prompt deduplication, commutative mirror filtering, and answer-diversity guards
- [x] Progressive intra-session curve and live adaptive difficulty modulation
- [x] Expanded Algebra, Fractions, Percentages, and Decimals generators with operand-aware hints
- [x] Unified `XpCalculator` with difficulty/topic multipliers, accuracy/streak/pace bonuses, anti-spam floor, and polynomial leveling

## Planned Enhancements

- [ ] App showcase screenshots in `docs/screenshots/` and `README.md`
- [ ] First-run onboarding guide explaining adaptive difficulty and daily streaks
- [ ] Custom drill builder (user-selectable topic mix, operand bounds, and timer length)
- [ ] Milestone badges and local stats summary card export
- [ ] Android home screen streak widget
