import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/core/database/database_metadata_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../drift/app_database/generated/schema.dart';

void main() {
  // Several tests reopen a file on purpose, always after closing the previous
  // connection or using a separate one.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('schema', () {
    test('a new database matches the exported v1 snapshot', () async {
      final verifier = SchemaVerifier(GeneratedHelper());
      final connection = await verifier.startAt(1);
      final db = AppDatabase(connection);
      addTearDown(db.close);

      await verifier.migrateAndValidate(db, 1);
    });

    test('onCreate builds a schema equal to the table definitions', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await db.validateDatabaseSchema();
    });

    test('foreign key enforcement is on', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final row = await db.customSelect('PRAGMA foreign_keys').getSingle();

      expect(row.read<int>('foreign_keys'), 1);
    });

    test('refuses to open a newer database and keeps its data', () async {
      final directory = Directory.systemTemp.createTempSync('fluentpath_db');
      addTearDown(() => directory.deleteSync(recursive: true));
      final file = File(p.join(directory.path, 'test.sqlite'));

      final current = AppDatabase(NativeDatabase(file));
      await DriftDatabaseMetadataRepository(current)
          .recordLaunch(DateTime.utc(2026, 1, 1));
      // Pretend a future app version wrote this file.
      await current.customStatement('PRAGMA user_version = 99');
      await current.close();

      final older = AppDatabase(NativeDatabase(file));
      await expectLater(
        older.customSelect('SELECT 1').get(),
        throwsA(isA<UnsupportedSchemaMigration>()),
      );
      await older.close();

      final raw = NativeDatabase(file);
      final inspector = _RawDatabase(raw);
      addTearDown(inspector.close);
      final rows = await inspector
          .customSelect('SELECT COUNT(*) AS total FROM database_metadata')
          .getSingle();
      expect(rows.read<int>('total'), 2);
    });
  });

  group('DriftDatabaseMetadataRepository', () {
    late AppDatabase db;
    late DatabaseMetadataRepository repository;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repository = DriftDatabaseMetadataRepository(db);
    });
    tearDown(() => db.close());

    test('returns null for an unknown key', () async {
      expect(await repository.read('missing'), isNull);
    });

    test('keeps the first launch and updates the latest launch', () async {
      final first = DateTime.utc(2026, 1, 1, 8);
      final second = DateTime.utc(2026, 1, 2, 9);

      await repository.recordLaunch(first);
      await repository.recordLaunch(second);

      expect(
        await repository.read(MetadataKeys.firstLaunchedAt),
        first.toIso8601String(),
      );
      expect(
        await repository.read(MetadataKeys.lastLaunchedAt),
        second.toIso8601String(),
      );
    });

    test('stores timestamps as UTC ISO 8601 text', () async {
      await repository.recordLaunch(DateTime(2026, 3, 4, 5, 6, 7));

      final row = await db
          .customSelect(
            'SELECT typeof(updated_at) AS type, updated_at AS raw '
            'FROM database_metadata LIMIT 1',
          )
          .getSingle();

      expect(row.read<String>('type'), 'text');
      expect(row.read<String>('raw'), endsWith('Z'));
      expect(
        DateTime.parse(row.read<String>('raw')),
        DateTime(2026, 3, 4, 5, 6, 7).toUtc(),
      );
    });

    test('data survives closing and reopening the database', () async {
      final directory = Directory.systemTemp.createTempSync('fluentpath_db');
      addTearDown(() => directory.deleteSync(recursive: true));
      final file = File(p.join(directory.path, 'test.sqlite'));
      final launch = DateTime.utc(2026, 5, 5);

      final writer = AppDatabase(NativeDatabase(file));
      await DriftDatabaseMetadataRepository(writer).recordLaunch(launch);
      await writer.close();

      final reader = AppDatabase(NativeDatabase(file));
      final stored = await DriftDatabaseMetadataRepository(reader)
          .read(MetadataKeys.firstLaunchedAt);
      await reader.close();

      expect(stored, launch.toIso8601String());
    });

    test('a failed transaction is rolled back', () async {
      await expectLater(
        db.transaction(() async {
          await repository.recordLaunch(DateTime.utc(2026));
          throw StateError('boom');
        }),
        throwsStateError,
      );

      expect(await repository.read(MetadataKeys.firstLaunchedAt), isNull);
    });
  });
}

/// Opens a file without running AppDatabase migrations, so a test can inspect
/// it. Reports the file's own version to avoid triggering any migration.
class _RawDatabase extends AppDatabase {
  _RawDatabase(super.executor);

  @override
  int get schemaVersion => 99;
}
