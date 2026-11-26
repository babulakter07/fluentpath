import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:fluentpath/core/database/tables/database_metadata_table.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [DatabaseMetadata])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The on-device database, in application-private storage. Queries run on a
  /// background isolate.
  AppDatabase.onDevice()
    : super(
        driftDatabase(
          name: fileName,
          native: const DriftNativeOptions(
            databaseDirectory: getApplicationSupportDirectory,
          ),
        ),
      );

  static const String fileName = 'fluentpath';

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    // Drift also calls this for downgrades. Fail loudly instead of guessing:
    // silently continuing or recreating tables could destroy learner data.
    // Every schemaVersion bump must add an explicit step here.
    onUpgrade: (migrator, from, to) async {
      throw UnsupportedSchemaMigration(from: from, to: to);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

class UnsupportedSchemaMigration implements Exception {
  const UnsupportedSchemaMigration({required this.from, required this.to});

  final int from;
  final int to;

  @override
  String toString() => 'No migration path from schema $from to $to.';
}
