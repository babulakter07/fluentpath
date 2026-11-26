import 'dart:convert';

import 'package:fluentpath/features/content/data/content_importer.dart';
import 'package:fluentpath/features/content/data/content_pack_parser.dart';
import 'package:fluentpath/features/content/domain/content_pack.dart';
import 'package:fluentpath/features/content/domain/content_synchronizer.dart';
import 'package:fluentpath/features/content/domain/content_validator.dart';
import 'package:flutter/services.dart';

/// Brings the database up to date with the content shipped in the app.
class BundledContentSynchronizer implements ContentSynchronizer {
  BundledContentSynchronizer(this._importer, this._assets);

  static const String manifestPath = 'assets/content/manifest.json';

  final ContentImporter _importer;
  final AssetBundle _assets;

  @override
  Future<void> synchronize() async {
    await _importer.importPacks(await loadPacks());
  }

  Future<List<ContentPack>> loadPacks() async {
    final manifest = jsonDecode(await _assets.loadString(manifestPath));
    if (manifest case {'packs': final List<Object?> files}
        when files.every((file) => file is String)) {
      return [
        for (final file in files.cast<String>())
          const ContentPackParser().parse(
            await _assets.loadString('assets/content/$file'),
            sourceName: file,
          ),
      ];
    }
    throw const ContentValidationException([
      'manifest.json: expected {"packs": [file names]}',
    ]);
  }
}
