import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:fluentpath/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('every upgrade path produces the exported schema', () {
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      for (final toVersion in versions.skip(i + 1)) {
        test('from $fromVersion to $toVersion', () async {
          final schema = await verifier.schemaAt(fromVersion);
          final db = AppDatabase(schema.newConnection());
          addTearDown(db.close);
          await verifier.migrateAndValidate(db, toVersion);
        });
      }
    }
  });

  // The schema verifier alone does not catch every difference, such as a CHECK
  // constraint missing from a snapshot. Compare the SQL SQLite actually stored.
  test('an upgraded database has the same SQL as a new one', () async {
    Future<Map<String, String>> storedSql(AppDatabase db) async {
      final rows = await db
          .customSelect(
            'SELECT name, sql FROM sqlite_master WHERE sql IS NOT NULL',
          )
          .get();
      return {
        for (final row in rows)
          row.read<String>('name'): row
              .read<String>('sql')
              .replaceAll(RegExp(r'[\s"]+'), ''),
      };
    }

    final upgraded = AppDatabase((await verifier.schemaAt(1)).newConnection());
    addTearDown(upgraded.close);
    final fresh = AppDatabase(NativeDatabase.memory());
    addTearDown(fresh.close);

    final upgradedSql = await storedSql(upgraded);
    final freshSql = await storedSql(fresh);

    expect(upgradedSql.keys, unorderedEquals(freshSql.keys));
    for (final name in freshSql.keys) {
      // v1 created this table, with the same definition in both.
      expect(upgradedSql[name], freshSql[name], reason: name);
    }
  });

  test('migrating from v2 to v3 keeps review schedules', () async {
    final schema = await verifier.schemaAt(2);
    const at = '2026-01-02T03:04:05.000Z';
    for (final sql in [
      "INSERT INTO learning_levels VALUES ('A1', 1, 'a', 'b')",
      'INSERT INTO vocabulary (id, pack_id, level_code, word, '
          'part_of_speech, ipa, definition_en, meaning_bn, category) '
          "VALUES ('w', 'p', 'A1', 'w', 'noun', 'w', 'd', 'm', 'c')",
      'INSERT INTO user_profiles (id, display_name, current_level_code, '
          "created_at, updated_at) VALUES (1, 'n', 'A1', '$at', '$at')",
      'INSERT INTO user_vocabulary (id, profile_id, vocabulary_id, added_at) '
          "VALUES (1, 1, 'w', '$at')",
      'INSERT INTO vocabulary_review_schedule (user_vocabulary_id, state, '
          "stability, repetitions, due_at) VALUES (1, 'review', 9.5, 4, '$at')",
    ]) {
      schema.rawDatabase.execute(sql);
    }

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 3);

    final row = (await db.select(db.vocabularyReviewSchedule).get()).single;
    expect((row.state, row.stability, row.repetitions), ('review', 9.5, 4));
    expect(row.step, isNull);
  });

  test('migrating from v1 to v2 keeps existing rows', () async {
    const stored = '2026-01-02T03:04:05.000Z';
    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.customStatement(
          'INSERT INTO database_metadata (key, value, updated_at) '
          "VALUES ('first_launched_at', '$stored', '$stored')",
        );
      },
      validateItems: (newDb) async {
        final row = await newDb
            .customSelect(
              'SELECT key, value, updated_at FROM database_metadata',
            )
            .getSingle();
        expect(row.read<String>('key'), 'first_launched_at');
        expect(row.read<String>('value'), stored);
        expect(row.read<String>('updated_at'), stored);
      },
    );
  });

  test('a failed migration leaves the v1 database unchanged', () async {
    final schema = await verifier.schemaAt(1);
    // Occupy a name that the migration needs, so it fails part way through.
    schema.rawDatabase.execute('CREATE TABLE user_xp_history (x INTEGER)');

    final db = AppDatabase(schema.newConnection());
    await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
    await db.close();

    final tables = schema.rawDatabase
        .select("SELECT name FROM sqlite_master WHERE type = 'table'")
        .map((row) => row['name'] as String)
        .toSet();
    expect(tables, {'database_metadata', 'user_xp_history'});
    expect(
      schema.rawDatabase.select('PRAGMA user_version').single.values.single,
      1,
    );
  });
}
