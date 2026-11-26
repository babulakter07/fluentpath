import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/core/database/database_metadata_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.onDevice();
  ref.onDispose(database.close);
  return database;
});

final databaseMetadataRepositoryProvider = Provider<DatabaseMetadataRepository>(
  (ref) => DriftDatabaseMetadataRepository(ref.watch(appDatabaseProvider)),
);
