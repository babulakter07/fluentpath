import 'package:fluentpath/features/content/domain/content_types.dart';

class PlacementBand {
  const PlacementBand({required this.levelCode, required this.questions});

  final String levelCode;
  final List<Exercise> questions;
}

/// Estimates a starting level. Bands are taken from easiest to hardest; the
/// learner starts at the first band they have not mastered. This is a short
/// screening estimate of grammar and vocabulary, not a CEFR certificate.
class PlacementEngine {
  const PlacementEngine._();

  static const double passShare = 0.75;

  static bool passes(int correct, int total) =>
      total > 0 && correct / total >= passShare;

  /// The result once testing stops at [levelCode] with a failed band.
  /// Someone who gets at most a quarter of the first band right starts at A0.
  static String levelAfterFailure(
    String levelCode,
    int correct,
    int total, {
    required bool isFirstBand,
  }) {
    if (isFirstBand && correct * 4 <= total) return 'A0';
    return levelCode;
  }

  /// The result when every band is passed.
  static const String topLevel = 'C1';
}
