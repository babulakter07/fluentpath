/// Application bookkeeping (`database_metadata` has its own file).
library;

import 'package:drift/drift.dart';

/// Settings that must travel with a database backup. Device-only preferences
/// stay in shared_preferences.
@DataClassName('AppSettingRow')
class AppSettingEntries extends Table {
  @override
  String get tableName => 'app_settings';

  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Which version of each content pack has been imported.
@DataClassName('ContentVersionRow')
class ContentVersions extends Table {
  TextColumn get packId => text()();
  IntColumn get version => integer()();
  DateTimeColumn get importedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {packId};

  @override
  List<String> get customConstraints => ['CHECK (version >= 1)'];
}

@DataClassName('DownloadedContentRow')
class DownloadedContent extends Table {
  TextColumn get contentKey => text()();
  TextColumn get relativePath => text()();
  IntColumn get sizeBytes => integer()();
  TextColumn get sha256 => text()();
  DateTimeColumn get downloadedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {contentKey};

  @override
  List<String> get customConstraints => [
    'CHECK (size_bytes >= 0)',
    "CHECK (relative_path <> '' AND relative_path NOT LIKE '/%' "
        "AND instr(relative_path, '..') = 0 "
        "AND instr(relative_path, ':') = 0)",
  ];
}
