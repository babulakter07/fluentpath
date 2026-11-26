# Database

Drift on SQLite. File: `fluentpath.sqlite` in application-private storage
(`getApplicationSupportDirectory`). Queries run on a background isolate.
Current schema version: **3**. Definitions are in `lib/core/database/tables/`;
the exact SQL of each version is in `drift_schemas/`.

## Tables

| Area | Tables |
|---|---|
| Content | `learning_levels`, `courses`, `modules`, `lessons`, `lesson_contents`, `grammar_topics`, `vocabulary`, `vocabulary_examples`, `vocabulary_relations`, `lesson_vocabulary`, `exercises`, `exercise_options`, `audio_assets`, `reading_passages` |
| Profile | `user_profiles`, `user_learning_preferences`, `user_learning_goals` |
| History | `user_lesson_progress`, `user_answers`, `learning_sessions`, `daily_learning_goals`, `daily_challenges` |
| Vocabulary review | `user_vocabulary`, `vocabulary_review_schedule`, `vocabulary_review_history` |
| Speaking and writing | `speaking_sessions`, `speaking_attempts`, `pronunciation_results`, `writing_submissions`, `writing_corrections`, `mistake_notebook`, `conversation_scenarios` |
| Adaptive learning | `user_skill_scores`, `user_weak_topics`, `learning_recommendations` |
| Gamification | `learning_streaks`, `user_achievements`, `user_xp_history` |
| Application | `app_settings`, `content_versions`, `downloaded_content`, `database_metadata` |

`vocabulary_relations` (synonyms and antonyms) and `lesson_vocabulary` are in
addition to the tables in the specification.

Many tables have no code that uses them yet. Their columns are a first design
that may need a migration when the feature is built.

## Relationships and ownership

- **Content** has stable text IDs. Updates upsert rows and set `is_retired` on
  rows a newer pack no longer has. Child rows that learner data never points to
  (lesson sections, answer options, examples) are replaced.
- **Learner tables** carry `profile_id`, directly or through a parent row.
  Deleting a profile cascades to its data.
- References from learner data **to content do not cascade**, so SQLite refuses
  to delete content that has history.
- Audio and recordings are stored as files. The database keeps relative paths;
  `audio_assets` and `downloaded_content` reject absolute and `..` paths.
  `speaking_attempts.recording_path` has no such check yet; add validation with
  the recording feature.
- `pronunciation_results.method` allows only `transcriptWordMatch`, so a
  speech-to-text word match cannot be stored as phoneme-level scoring.
- `user_xp_history` is unique on `(profile_id, source_key)`, so repeating an
  action cannot earn the same reward twice.

## Rules

- `PRAGMA foreign_keys = ON` is set on every open.
- Instants are UTC, stored as ISO 8601 text (`store_date_time_values_as_text`
  in `build.yaml`). Convert with `.toUtc()` before writing. Do not change this
  option after release.
- Columns named `local_date` are the learner's calendar day (`YYYY-MM-DD`), not
  UTC instants, so streaks follow the day the learner experienced.
- Multi-row changes use `db.transaction`.
- Downgrades throw `UnsupportedSchemaMigration`. Upgrades run in a transaction.
  Tables are never dropped and recreated.

## Repositories

| Repository | Covers | Added |
|---|---|---|
| `DatabaseMetadataRepository` | launch bookkeeping | Phase 1 |
| `ContentRepository` + `ContentImporter` | levels, lessons, vocabulary search, content import | Phase 2 |
| `ProfileRepository` | create, read active, delete | Phase 2 |
| `ProgressRepository` | lesson progress and answers | Phase 2 |

| `StudyVocabularyRepository` | favorites, notes, FSRS review queue | after Phase 2 |
| `MistakeRepository` | answers and mistake notebook | after Phase 2 |
| `ActivityRepository` | study time, streaks, XP, badges, history deletion | after Phase 2 |
| `SpeakingRepository` | transcript attempts | after Phase 2 |

Recommendations and skill accuracy are computed when needed, not stored.
Writing has no repository yet.

## Migration history

| Version | Change |
|---|---|
| 1 | `database_metadata` |
| 2 | All other tables and indexes. Existing rows are untouched. |
| 3 | Adds `vocabulary_review_schedule.step` for FSRS. Existing rows are untouched. |

## Changing the schema

1. Change the tables and increase `schemaVersion`.
2. `dart run build_runner build`. **Resolve every Drift warning before the next
   step.** If Drift cannot read a constraint (for example one built from a
   variable), it is left out of the snapshot, and upgraded databases will be
   missing it.
3. `dart run drift_dev make-migrations` (writes the new snapshot in
   `drift_schemas/` and updates `app_database.steps.dart`).
4. Add the new `fromXToY` step in `AppDatabase._upgrade`.
5. Add tests that migrate real rows and verify that they survive.
6. `flutter test`. This includes a comparison of the SQL in an upgraded database
   and a new one.

Commit `drift_schemas/`. Once a version has shipped, never edit or regenerate
its snapshot.

## Not yet implemented

Backup and restore, multi-profile switching in the app, and performance tests on
a real device. Vocabulary search has only a host-machine test with 20,000 rows.

Android's automatic app backup is still at its default (enabled). Review it with
the privacy and backup work, since it can copy learner data to the user's Google
account.
