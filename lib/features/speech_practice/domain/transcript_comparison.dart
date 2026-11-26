/// Word-level comparison of what was expected with what was typed or
/// transcribed. This is not pronunciation scoring.
library;

import 'dart:math';

enum WordMatch { matched, missing, extra }

class ComparedWord {
  const ComparedWord(this.word, this.match);

  final String word;
  final WordMatch match;
}

class TranscriptComparison {
  const TranscriptComparison(this.words);

  /// Expected words in order (matched or missing), with extra words inserted
  /// where they were said.
  final List<ComparedWord> words;

  int get matched =>
      words.where((word) => word.match == WordMatch.matched).length;

  int get expected =>
      words.where((word) => word.match != WordMatch.extra).length;

  bool get isExact =>
      words.every((word) => word.match == WordMatch.matched) && expected > 0;

  static List<String> tokenize(String text) => text
      .replaceAll(RegExp('[‘’]'), "'")
      .toLowerCase()
      .split(RegExp(r"[^a-z0-9']+"))
      .map((word) => word.replaceAll(RegExp(r"^'+|'+$"), ''))
      .where((word) => word.isNotEmpty)
      .toList();

  /// Aligns the two word lists using their longest common subsequence.
  factory TranscriptComparison.of(String expectedText, String actualText) {
    final expected = tokenize(expectedText);
    final actual = tokenize(actualText);
    final lengths = List.generate(
      expected.length + 1,
      (_) => List<int>.filled(actual.length + 1, 0),
    );
    for (var i = expected.length - 1; i >= 0; i--) {
      for (var j = actual.length - 1; j >= 0; j--) {
        lengths[i][j] = expected[i] == actual[j]
            ? lengths[i + 1][j + 1] + 1
            : max(lengths[i + 1][j], lengths[i][j + 1]);
      }
    }
    final words = <ComparedWord>[];
    var i = 0;
    var j = 0;
    while (i < expected.length || j < actual.length) {
      if (i < expected.length &&
          j < actual.length &&
          expected[i] == actual[j]) {
        words.add(ComparedWord(expected[i], WordMatch.matched));
        i++;
        j++;
      } else if (j < actual.length &&
          (i == expected.length || lengths[i][j + 1] >= lengths[i + 1][j])) {
        words.add(ComparedWord(actual[j], WordMatch.extra));
        j++;
      } else {
        words.add(ComparedWord(expected[i], WordMatch.missing));
        i++;
      }
    }
    return TranscriptComparison(words);
  }
}
