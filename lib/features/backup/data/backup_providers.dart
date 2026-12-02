import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:fluentpath/core/database/database_providers.dart';
import 'package:fluentpath/features/backup/data/drift_backup_repository.dart';
import 'package:fluentpath/features/backup/domain/backup_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lets the learner choose where a backup goes and which one to open, using
/// the system file picker, so no storage permission is needed.
abstract interface class BackupFiles {
  /// False if the learner cancelled.
  Future<bool> save(String fileName, String content);

  /// Null if the learner cancelled.
  Future<String?> open();
}

class DeviceBackupFiles implements BackupFiles {
  @override
  Future<bool> save(String fileName, String content) async =>
      await FilePicker.saveFile(
        fileName: fileName,
        bytes: Uint8List.fromList(utf8.encode(content)),
        mimeType: 'application/json',
      ) !=
      null;

  @override
  Future<String?> open() async {
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    final length = await file.length() ?? 0;
    if (length > DriftBackupRepository.maxLength) {
      throw const BackupException(BackupProblem.notABackup, 'too large');
    }
    try {
      return utf8.decode(await file.readAsBytes());
    } on FormatException {
      throw const BackupException(BackupProblem.notABackup);
    }
  }
}

final backupRepositoryProvider = Provider<BackupRepository>(
  (ref) => DriftBackupRepository(ref.watch(appDatabaseProvider)),
);

final backupFilesProvider = Provider<BackupFiles>((ref) => DeviceBackupFiles());
