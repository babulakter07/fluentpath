# FluentPath

*Your Journey to English Fluency.*

An offline-first English learning app, with Bangla or English explanations.

**Status: Phase 1 (project foundation).** The app has its navigation shell,
design system, localization, settings and database foundation. It has no
learning content or learning features yet.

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
