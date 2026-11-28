# AGENTS.md

## Project Overview
- **App:** ZenMath, an offline-first Android mental math practice and analytics application
- **Package Name:** `com.akashiverse.zenmath`
- **Flutter Version:** `3.44.0` (stable channel, cloud builds only)
- **Architecture & Design Docs:** See `docs/ARCHITECTURE.md`, `docs/DESIGN_SYSTEM.md`, and `docs/ROADMAP.md`

## Critical Constraints
1. **NEVER run `flutter` commands locally** (`flutter run`, `flutter build`, `flutter test`, etc.).
2. **NEVER run `dart` commands locally**. Neither SDK is installed in this environment.
3. **100% Cloud CI/CD:** All `build_runner` code generation, `flutter test`, and release APK builds run in GitHub Actions (`.github/workflows/build-release.yml`).
4. **Local tools available:** `git`, `gh` CLI, and `adb` (Android Debug Bridge).
5. **Style rules:** Zero em dashes in code, docs, or UI copy. Zero emojis in app UI. Honor `docs/DESIGN_SYSTEM.md` (Warm Editorial Ink, zero Material switches/dropdowns/snackbars, zero card drop shadows).

## Development & Release Workflow

1. **Branch, Edit, and Push:**
   Create a feature branch, keep commit subjects `<= 72` characters, open a PR via `gh pr create`, and merge to `main`.
   *(Note: Never edit `@collection` fields in `lib/data/models/` without keeping valid Isar 3.1.0+1 annotations for `build_runner`.)*
2. **Monitor Cloud Build:**
   Every push to `main` triggers `.github/workflows/build-release.yml`.
   ```bash
   gh run list -L 1
   gh run watch <run_id> --exit-status
   ```
   Inspect failures with `gh run view <run_id> --log-failed`.
3. **Install Release APK on Device (only when requested):**
   ```bash
   ./update_app.sh
   ```

## Troubleshooting
- **`INSTALL_FAILED_UPDATE_INCOMPATIBLE`:** Signature mismatch. Run `adb uninstall com.akashiverse.zenmath` then `./update_app.sh`.
- **Launch App Manually via ADB:**
  `adb shell monkey -p com.akashiverse.zenmath -c android.intent.category.LAUNCHER 1`

## Repository Layout
```text
lib/
├── core/
│   ├── models/          # question_item.dart, question_session_engine.dart, xp_calculator.dart
│   ├── theme/           # Warm Editorial Ink palette, tokens, typography, spacing
│   ├── utils/           # animations.dart, haptics.dart
│   └── widgets/         # Custom zero-shadow, 1px-bordered UI primitives
├── data/
│   ├── models/          # Isar @collection schemas (DailyProgress, SessionScore, TopicStats)
│   └── isar_service.dart
├── features/            # play, practice, results, history, stats, settings, splash
├── providers/           # db, progress, settings, streak, theme
└── main.dart            # App root and GoRouter configuration
docs/                    # ARCHITECTURE.md, DESIGN_SYSTEM.md, ROADMAP.md
test/                    # Unit and widget tests executed by CI
tool/                    # Asset utilities (generate_icons.py)
```

## Static Verification Checklist
Because local SDK execution is unavailable, verify edits manually before pushing:
- Confirm all relative imports and `package:zenmath/...` paths exist.
- Check constructor parameters, `const` correctness, and null safety across edited files.
- Keep pure-Dart domain models (`xp_calculator.dart`, `question_session_engine.dart`) free of `package:flutter` imports unless explicitly required.
