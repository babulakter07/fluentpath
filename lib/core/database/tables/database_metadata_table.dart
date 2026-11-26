import 'package:drift/drift.dart';

/// Key/value facts about this database file itself.
@DataClassName('DatabaseMetadataRow')
class DatabaseMetadata extends Table {
  TextColumn get key => text().withLength(min: 1, max: 100)();
  TextColumn get value => text()();

  /// UTC, stored as ISO 8601 text (see build.yaml).
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
