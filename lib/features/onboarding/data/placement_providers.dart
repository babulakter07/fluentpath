import 'package:fluentpath/features/content/data/content_pack_parser.dart';
import 'package:fluentpath/features/onboarding/domain/placement_engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const String placementAssetPath = 'assets/placement/placement.json';

List<PlacementBand> parsePlacement(String source) => [
  for (final (level, questions) in const ContentPackParser().parseQuestionBands(
    source,
    sourceName: placementAssetPath,
  ))
    PlacementBand(levelCode: level, questions: questions),
];

final placementBandsProvider = FutureProvider<List<PlacementBand>>(
  (ref) async =>
      parsePlacement(await rootBundle.loadString(placementAssetPath)),
);
