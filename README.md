# FluentPath

*Your Journey to English Fluency.*

An offline-first English learning app, with Bangla or English explanations.

**Status: core learning works; several modules are still missing.**

| Area | State |
|---|---|
| Onboarding, placement estimate, learner profile | Built |
| Home dashboard, recommendations, streak, XP, badges | Built |
| Lessons, grammar topics, quizzes, level locking | Built |
| Vocabulary search, notebook, FSRS flashcards | Built |
| Mistake notebook, statistics, 7-day chart | Built |
| Listening (dictation with device text-to-speech) | Built; needs device testing |
| Speaking and shadowing (device speech recognition) | Built; needs device testing |
| Daily challenge | Quiz only |
| Voice recording, recorded audio lessons | Not built |
| Writing studio, Career English, conversation practice | Not built |
| AI tutor | Not built (tab says so) |
| Reminders and notifications | Not built |
| Backup and restore | Not built |
| App icon, splash screen, release signing | Not built |

Content is small (one lesson per level) and has not had human language review.

## Requirements

| Tool | Verified with |
|---|---|
| Flutter (stable) | 3.50.0 |
| Dart | 3.14.0 |
| JDK | 17 |
| Android SDK | platforms 36 and 37, NDK 28.2.13676358 |

## Setup

```powershell
flutter pub get
dart run build_runner build      # Drift code
flutter gen-l10n                 # localizations (also run by flutter build/run)
flutter run                      # needs an Android device or emulator
```

The first test run or build needs internet access: the `sqlite3` package's build
hook downloads a prebuilt SQLite library from GitHub. If that download times
out, run the command again. This is a build-time requirement only; the installed
app works offline.

## Checks

```powershell
flutter analyze
flutter test                     # unit, database and widget tests
flutter test integration_test    # needs an Android device or emulator
```

## Changing the database schema

Never edit the schema without a migration. See [docs/database.md](docs/database.md).

## Adding or changing text

Edit both `lib/l10n/app_en.arb` and `lib/l10n/app_bn.arb`. Import Material widgets
from `package:material_ui/material_ui.dart`, **not** `package:flutter/material.dart`.

## Release builds

Not ready for release. `android/app/build.gradle.kts` still signs release builds
with the debug key. Signing, app icon, native splash screen and Play Store
settings are Phase 7 work.

## Documentation

- [Architecture and decisions](docs/architecture.md)
- [Database](docs/database.md)
- [Learning content](docs/content.md)
