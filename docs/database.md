# Database

Drift on SQLite. File: `fluentpath.sqlite` in application-private storage
(`getApplicationSupportDirectory`). Queries run on a background isolate.

## Schema version 1

| Table | Columns | Purpose |
|---|---|---|
| `database_metadata` | `key` (PK, 1–100 chars), `value`, `updated_at` | Facts about this database file |

Keys in use: `first_launched_at`, `last_launched_at`.

The learning, profile, history and gamification tables are Phase 2 work and will
arrive as schema version 2.

## Rules

- `PRAGMA foreign_keys = ON` is set on every open.
- `DateTime` values are UTC, stored as ISO 8601 text
  (`store_date_time_values_as_text` in `build.yaml`). Convert with `.toUtc()`
  before writing. Do not change this option after release.
- Multi-row changes use `db.transaction`.
- Upgrades and downgrades without an explicit migration throw
  `UnsupportedSchemaMigration`. Tables are never dropped and recreated.

## Changing the schema

1. Change the tables and increase `schemaVersion`.
2. `dart run build_runner build`
3. `dart run drift_dev make-migrations` (writes the new snapshot in
   `drift_schemas/`, plus step-by-step helpers and migration test files).
4. Replace the `throw` in `onUpgrade` with the generated step-by-step migration,
   still throwing for downgrades.
5. Add tests that migrate real rows and verify that they survive.
6. `flutter test`

Commit `drift_schemas/`. It is the record of every released schema.

## Not yet implemented

Backup and restore, migration tests between versions (only version 1 exists),
large-dataset performance tests and multi-profile support.

Android's automatic app backup is still at its default (enabled). Review it with
the privacy and backup work, since it can copy learner data to the user's Google
account.
