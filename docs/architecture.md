# Architecture

## Layout

```
lib/
  main.dart
  app/               composition: bootstrap, app widget, router, shell, startup gate
  core/              shared by all features
    database/        Drift database, tables, providers
    design_system/   theme tokens and reusable widgets
  features/<name>/
    domain/          models and repository contracts (pure Dart)
    data/            repository implementations
    presentation/    screens and Riverpod controllers
  l10n/              ARB files (generated code in l10n/generated)
```

A feature gets only the layers it needs. `settings` has all three. The tab
screens have `presentation` only, because they have no logic yet.

## Dependency rules

1. `presentation` depends on `domain`, never on `data` or Drift.
2. `domain` imports no Flutter, Drift or plugin code.
3. `data` implements `domain` contracts.
4. `core` never imports from `features`.
5. Features do not import each other's `data` or `presentation`. `app/` wires
   features together; for example `ProfileScreen` receives `onOpenSettings`.
6. Widgets hold no business logic.

These rules are enforced by review, not yet by tooling.

## Decisions

### 1. Material comes from `material_ui`
The Flutter 3.50 template, `go_router` 18 and `flutter_riverpod` 3.5 use the
standalone `material_ui` package. Mixing it with `flutter/material.dart` gives
two incompatible sets of the same types. Localization delegates likewise come
from `material_ui`. The generated `AppLocalizations.localizationsDelegates` list
references the old Material delegate, so it is **not** used.

Before adding any package that renders Material widgets (for example
`fl_chart`), check that it works alongside `material_ui`.

### 2. Riverpod without code generation
Plain providers keep the build simple; Drift is the only code generator besides
localization. Riverpod 3's automatic retry is disabled so failures are shown and
retried deliberately.

### 3. Interfaces only at real boundaries
Repositories have interfaces because they cross into storage and are faked in
tests. There are no pass-through use-case classes; add one when logic spans
several repositories (as the recommendation engine will).

### 4. GoRouter `StatefulShellRoute.indexedStack`
Each of the five tabs keeps its own navigation stack. Full-screen flows such as
onboarding will be routes outside the shell.

### 5. Settings storage
Theme and explanation language are device preferences in `shared_preferences`,
loaded before the first frame. Learner data belongs in SQLite so that backup and
restore cover it. They have one source of truth: explanation language is not
duplicated in `user_learning_preferences`. **Open for Phase 7:** make backup
include these preferences, or move them into the database.

### 6. One "explanation language" setting
It currently selects the language of the whole interface (Bangla by default).
English tab labels with Bangla explanations would need a second, separate
"interface language" setting.

### 7. System fonts
Fetching fonts at runtime would break offline use. Android's Roboto and Noto
Sans Bengali cover both scripts.

### 8. Startup gate
The first screen appears only after a database write and the content import
succeed, so open, migration or content failures show a retry screen instead of
failing later. Every launch parses and validates all bundled packs and imports
only newer ones. Revisit this (for example, check versions from the manifest
first) when there is much more content.

### 11. Content as versioned JSON with stable IDs
Content is authored in JSON, validated, and imported into SQLite. Retiring
instead of deleting keeps learner history valid. Bundled packs are checked
structurally; there are no checksums because the signed app package already
protects them. Downloaded packs will need checksums. See
[content.md](content.md).

### 9. Packages are added in the phase that uses them
This avoids unused native code and permissions. On 2026-11-26 the following
resolved together with the current dependencies in a `pub add --dry-run`. That
checks version constraints only; **none has been built or tested yet.**

| Package | Version | Phase |
|---|---|---|
| just_audio | 0.10.6 | 5 |
| record | 7.2.0 | 5 |
| flutter_tts | 4.2.5 | 5 |
| speech_to_text | 7.5.0 | 5 |
| flutter_local_notifications | 23.0.4 | 6 |
| timezone | 0.11.2 | 6 |
| fl_chart | 1.3.1 | 4 |
| flutter_secure_storage | 11.2.0 | only if needed |

The specification's phase plan (section 16) does not assign notifications to a
phase; Phase 6 is proposed.

### 10. SQLite native library
`sqlite3` 3.x bundles SQLite through Dart build hooks. The `+eol` packages
`sqlite3_flutter_libs` and `sqlcipher_flutter_libs` in the lock file are empty
transitive dependencies of `drift_flutter`. The database is not encrypted.

## Learning rules

These live in plain Dart under `domain/` and have unit tests.

- **Placement:** bands A1 to C1, four questions each. 75% passes a band; the
  learner starts at the first band not passed (A0 if at most one of the first
  four is right). It is a short screening estimate, not a CEFR assessment.
- **Lesson completion:** 70% on the assessment.
- **Level advance:** every lesson in the level completed, averaging 80%. The
  learner confirms it. With one lesson per level this is a weak signal; add a
  level assessment before relying on it.
- **Review:** FSRS through the `fsrs` package. "Mastered" means review state,
  stability of 21 days or more and at least three reviews.
- **Mistakes:** resolved after correct answers on two different days.
- **Study time:** logged only after the learner does something; under 5 seconds
  is ignored and one visit counts at most 30 minutes.
- **XP:** each source (lesson, resolved mistake, daily goal, challenge) pays once.
- **Speaking and dictation:** word alignment only. No pronunciation scoring.

## Shared features

`content`, `quiz`, `progress` and `profile` are used by other features,
including their widgets. This relaxes rule 5 for those four. Screens may import
a feature's `*_providers.dart` file to obtain a repository. Providers that
refresh after writes watch `learnerDataRevisionProvider`.

## App name and icon

The home-screen name is "Learn English" so the purpose is obvious and the name is
not cut off. The brand inside the app remains FluentPath. The name is set in
`AndroidManifest.xml` and `ios/Runner/Info.plist`. It is generic: use a distinctive
store title such as "FluentPath: Learn English" on Google Play.

The icon shows "ABC" in a speech bubble. Regenerate PNGs with
`tool/generate_icons.ps1`.

## Decisions added in version 1.1

- **No schema change.** The database stays at version 3. Writing uses the
  existing writing tables. Finished passages, role-plays and level tests are
  marked by unique `user_xp_history.source_key` values (`reading:<id>`,
  `listening:<id>`, `scenario:<id>`, `levelTest:<level>`, `weekly:<monday>`),
  so deleting learning history also resets them. The writing goal is in
  `app_settings`. `conversation_scenarios` is still unused: scripted role-plays
  are read from assets.
- **Level advance** now needs the lesson rule *and* 75% on a 20-question level
  test across the level.
- **Backup** is a versioned JSON file of learner tables with a SHA-256
  checksum, restored in one transaction. The checksum detects damage, not
  deliberate editing. Column names are checked against the schema and values
  are bound. Content is not included, so a backup that refers to unknown
  content is refused.
- **Android automatic backup is off.** The in-app backup replaces it.
- **Tutor and writing checker** sit behind `AiTutorProvider` and
  `WritingCorrector`. Both are offline rules and say so in the UI.
- **Voice recordings** are one temporary file, deleted on leaving the screen.
  Recording is separate from recognition because Android gives the microphone
  to one at a time.
- **Reminders** are inexact daily notifications. Settings are device
  preferences and are not backed up.
- **Listening** uses text-to-speech on the lesson passages. Listening answers
  are not stored, so they do not distort reading accuracy.
- **Study is saved when the app is hidden**, because Android may close it without
  disposing screens. Background time is not counted.
- **Daily-challenge XP is awarded when study is logged**, not when a screen is
  drawn.
- **On start and on return**, reminders are scheduled again (current timezone and
  language), and figures refresh if the date has changed.
- **Text limits count Unicode code points**, so Bangla text accepted by a field
  is also accepted when saved.
- **Load several lessons with `lessonsByIds`**, not `lesson` in a loop.
- **Online word search** is the only network use. It sits behind
  `OnlineDictionary`, sends only what `searchableTerm` accepts, and uses
  services that need no key, so no secret ships in the APK. Google, ChatGPT and
  Gemini are opened outside the app: showing their answers inside it would need a
  paid key held on a server. Tests use a fake and never reach the internet.
