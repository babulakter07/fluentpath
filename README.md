# FluentPath

*Your Journey to English Fluency.*

An offline-first English learning app, with Bangla or English explanations.

**Status (version 1.3.2): the modules in the specification are built. The app
is not yet ready for Google Play** (see the [checklist](docs/production-checklist.md)).

| Area | State |
|---|---|
| Onboarding, placement estimate, learner profile | Built |
| Home dashboard, recommendations, streak, XP, badges, weekly goal | Built |
| Course: 36 lessons (6 per level, A0 to C1), 229 words | Built; needs human language review |
| Lessons, grammar topics, quizzes, level locking, level test | Built |
| Vocabulary search, notebook, FSRS flashcards | Built |
| Mistake notebook, statistics, 7-day chart | Built |
| Reading Academy (tap-to-look-up, questions) | Built; the dictionary holds only lesson words |
| Listening Lab and dictation (device text-to-speech) | Built; needs device testing |
| Speaking, shadowing, record and play back | Built; needs device testing |
| Writing Studio (tasks, offline checker, history, weekly goal) | Built; the checker knows only common mistakes |
| Conversation practice and Career English (12 role-plays) | Built; scripted, replies are not graded |
| Study helper ("AI Tutor" tab) | Rule-based and labelled as not AI |
| Daily challenge (5 parts), weekly assessment | Built |
| Reminders with quiet hours | Built; needs device testing |
| Backup and restore | Built; file pickers need device testing |
| App icon, splash screen | Built |
| About screen (version and developer) | Built; update `app_info.dart` with `pubspec.yaml` |
| Release signing | Configured on the development machine; back up the key |
| Downloadable recorded audio lessons | Not built |
| Online word search for words the app lacks | Built; free dictionary and translation services, with links to Google, ChatGPT and Gemini |
| Video lessons in YouTube's player | Built; [the video list](docs/videos.md) is empty; needs device testing |
| Online AI tutor | Not built (interface only) |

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
app works offline; only the online word search needs a connection.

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

```powershell
flutter build apk --release --split-per-abi   # install on a phone
flutter build appbundle --release             # for Google Play
```

The APKs are written to `build/app/outputs/flutter-apk/`. Most phones need
`app-arm64-v8a-release.apk`.

**Signing.** Without `android/key.properties`, release builds use the debug key
and are for testing only. To sign a real release, create a keystore once:

```powershell
keytool -genkey -v -keystore android/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Then create `android/key.properties` (both files are ignored by Git):

```properties
storeFile=upload-keystore.jks
storePassword=...
keyPassword=...
keyAlias=upload
```

`storeFile` is relative to `android/`. Keep a copy of the keystore and passwords
somewhere safe. A phone with a debug-signed build cannot update to a
release-signed one: save a backup in the app, uninstall, install, then restore.
Version 1.0.0 has no backup, so first install a debug-signed 1.1.0 over it,
save the backup from that, and then switch.

## Documentation

- [Architecture and decisions](docs/architecture.md)
- [Database](docs/database.md)
- [Learning content](docs/content.md)
- [Production readiness checklist](docs/production-checklist.md)
- [Privacy policy (draft)](docs/privacy-policy.md)
- [Video lessons](docs/videos.md)
