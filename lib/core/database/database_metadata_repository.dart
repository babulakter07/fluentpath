import 'package:drift/drift.dart';
import 'package:fluentpath/core/database/app_database.dart';

abstract interface class DatabaseMetadataRepository {
  Future<String?> read(String key);

  /// Records the first launch once and the latest launch every time.
  Future<void> recordLaunch(DateTime now);
}

abstract final class MetadataKeys {
  static const String firstLaunchedAt = 'first_launched_at';
  static const String lastLaunchedAt = 'last_launched_at';
}

class DriftDatabaseMetadataRepository implements DatabaseMetadataRepository {
  DriftDatabaseMetadataRepository(this._db);

  final AppDatabase _db;

  @override
  Future<String?> read(String key) async {
    final query = _db.select(_db.databaseMetadata)
      ..where((row) => row.key.equals(key));
    return (await query.getSingleOrNull())?.value;
  }

  @override
  Future<void> recordLaunch(DateTime now) {
    final utc = now.toUtc();
    final timestamp = utc.toIso8601String();
    return _db.transaction(() async {
      await _db
          .into(_db.databaseMetadata)
          .insert(
            DatabaseMetadataCompanion.insert(
              key: MetadataKeys.firstLaunchedAt,
              value: timestamp,
              updatedAt: utc,
            ),
            mode: InsertMode.insertOrIgnore,
          );
      await _db
          .into(_db.databaseMetadata)
          .insertOnConflictUpdate(
            DatabaseMetadataCompanion.insert(
              key: MetadataKeys.lastLaunchedAt,
              value: timestamp,
              updatedAt: utc,
            ),
          );
    });
  }
}
