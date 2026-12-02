/// A small offline checker for common learner mistakes. It matches patterns;
/// it does not understand English, so it misses many errors and can be wrong.
library;

import 'package:fluentpath/features/content/domain/content_types.dart';

class WritingIssue {
  const WritingIssue({
    required this.start,
    required this.end,
    required this.suggestion,
    required this.explanation,
  });

  /// Offsets into the checked text.
  final int start;
  final int end;

  /// Replacement for the text between [start] and [end].
  final String suggestion;
  final LocalizedText explanation;
}

/// The seam for a better corrector, such as an optional online service.
abstract interface class WritingCorrector {
  /// Names the checker; stored with each saved correction.
  String get source;

  /// In text order, without overlaps.
  List<WritingIssue> check(String text);
}

class _Rule {
  const _Rule(
    this.pattern,
    this.fix,
    this.en,
    this.bn, {
    this.caseSensitive = false,
  });

  final String pattern;

  /// Returns null when the match is fine after all.
  final String? Function(RegExpMatch match, String text) fix;
  final String en;
  final String bn;
  final bool caseSensitive;
}

const Map<String, String> _misspellings = {
  'recieve': 'receive',
  'beleive': 'believe',
  'seperate': 'separate',
  'definately': 'definitely',
  'definitly': 'definitely',
  'occured': 'occurred',
  'untill': 'until',
  'tommorow': 'tomorrow',
  'tommorrow': 'tomorrow',
  'adress': 'address',
  'wich': 'which',
  'becuase': 'because',
  'beacuse': 'because',
  'freind': 'friend',
  'goverment': 'government',
  'enviroment': 'environment',
  'neccessary': 'necessary',
  'necessery': 'necessary',
  'accomodate': 'accommodate',
  'acheive': 'achieve',
  'writting': 'writing',
  'begining': 'beginning',
  'sucess': 'success',
  'succesful': 'successful',
  'grammer': 'grammar',
  'interveiw': 'interview',
  'responsability': 'responsibility',
  'experiance': 'experience',
  'collegue': 'colleague',
  'calender': 'calendar',
  'recomend': 'recommend',
  'diffrent': 'different',
  'beautifull': 'beautiful',
  'carefull': 'careful',
  'dont': "don't",
  'doesnt': "doesn't",
  'didnt': "didn't",
  'isnt': "isn't",
  'wasnt': "wasn't",
  'im': "I'm",
  'ive': "I've",
};

/// Uncountable nouns that learners often make plural.
const Map<String, String> _uncountable = {
  'informations': 'information',
  'advices': 'advice',
  'equipments': 'equipment',
  'furnitures': 'furniture',
  'homeworks': 'homework',
  'knowledges': 'knowledge',
  'luggages': 'luggage',
  'feedbacks': 'feedback',
};

const Map<String, String> _pastToBase = {
  'went': 'go',
  'came': 'come',
  'saw': 'see',
  'ate': 'eat',
  'did': 'do',
  'had': 'have',
  'made': 'make',
  'got': 'get',
  'took': 'take',
  'gave': 'give',
  'knew': 'know',
  'found': 'find',
  'told': 'tell',
  'said': 'say',
  'bought': 'buy',
  'wrote': 'write',
  'spoke': 'speak',
};

/// Words before "he/she/it" after which the base verb is correct, as in
/// "Does he have" or "Let it go".
const Set<String> _baseVerbAllowed = {
  'do',
  'does',
  'did',
  'will',
  'would',
  'can',
  'could',
  'should',
  'shall',
  'may',
  'might',
  'must',
  "don't",
  "doesn't",
  "didn't",
  "won't",
  "can't",
  'let',
  'make',
  'makes',
  'made',
  'help',
  'helps',
  'helped',
  'see',
  'saw',
  'watch',
  'watched',
  'hear',
  'heard',
  'if',
  'that',
  'than',
  'and',
  'or',
};

final RegExp _vowelStart = RegExp('^[aeiou]', caseSensitive: false);

/// Words whose first letter misleads about the first sound.
final RegExp _consonantSound = RegExp(
  r'^(uni(?!m|n|d)|use|usu|euro|eu|one\b|once|ubiquit|utili)',
  caseSensitive: false,
);
final RegExp _silentH = RegExp(
  r'^(hour|honest|honou?r|heir)',
  caseSensitive: false,
);

String? _previousWord(String text, int index) =>
    RegExp(r"([A-Za-z']+)\W*$")
        .firstMatch(text.substring(0, index))
        ?.group(1)
        ?.toLowerCase();

/// Keeps the capital letter of the text being replaced.
String _matchCase(String original, String replacement) =>
    original.isNotEmpty && original[0] != original[0].toLowerCase()
    ? replacement[0].toUpperCase() + replacement.substring(1)
    : replacement;

String? _lookUp(RegExpMatch match, Map<String, String> words) {
  final fixed = words[match[0]!.toLowerCase()];
  return fixed == null ? null : _matchCase(match[0]!, fixed);
}

class RuleBasedWritingChecker implements WritingCorrector {
  const RuleBasedWritingChecker();

  @override
  String get source => 'offlineRules';

  /// Earlier rules win when two matches overlap.
  static final List<_Rule> _rules = [
    _Rule(
      r"\b(I am|I'm) +agree\b",
      (_, _) => 'I agree',
      '"Agree" is a verb, so it does not need "am".',
      '"Agree" নিজেই verb, তাই "am" লাগে না।',
    ),
    _Rule(
      r'\b([A-Za-z]+)\s+\1\b',
      (m, _) =>
          const {'had', 'that'}.contains(m[1]!.toLowerCase()) ? null : m[1],
      'This word is written twice.',
      'শব্দটি দুইবার লেখা হয়েছে।',
    ),
    _Rule(
      r"(?<![A-Za-z'.])i(?![A-Za-z.])",
      (_, _) => 'I',
      'The pronoun "I" is always a capital letter.',
      '"I" সর্বনামটি সব সময় বড় হাতের অক্ষরে লিখতে হয়।',
      caseSensitive: true,
    ),
    _Rule(
      r'(?<=[^ \n.!?\d]) {2,}(?=[^ ])',
      (_, _) => ' ',
      'Use one space.',
      'একটি স্পেস ব্যবহার করুন।',
    ),
    _Rule(
      r' +(?=[,;!?]|[.:](\s|$))',
      (_, _) => '',
      'No space before punctuation.',
      'যতিচিহ্নের আগে স্পেস দেবেন না।',
    ),
    _Rule(
      r'([,;!?])(?=[A-Za-z])',
      (m, _) => '${m[1]} ',
      'Put a space after punctuation.',
      'যতিচিহ্নের পরে একটি স্পেস দিন।',
    ),
    _Rule(
      r'\b(a|an) +([A-Za-z]+)',
      (m, _) {
        final article = m[1]!;
        final word = m[2]!;
        // Single letters and abbreviations follow their spoken names.
        if (word.length == 1 || word == word.toUpperCase()) return null;
        // Here "A" is the name of the letter, as in "A is a vowel".
        if (const {'is', 'and', 'or', 'are'}.contains(word)) return null;
        final vowel =
            _silentH.hasMatch(word) ||
            (_vowelStart.hasMatch(word) && !_consonantSound.hasMatch(word));
        final wanted = vowel ? 'an' : 'a';
        return article.toLowerCase() == wanted
            ? null
            : '${_matchCase(article, wanted)} $word';
      },
      'Use "an" before a vowel sound and "a" before a consonant sound.',
      'স্বরধ্বনির আগে "an" এবং ব্যঞ্জনধ্বনির আগে "a" বসে।',
    ),
    _Rule(
      r"\b(he|she|it) +(don't|have)\b",
      (m, text) {
        if (_baseVerbAllowed.contains(_previousWord(text, m.start))) {
          return null;
        }
        final verb = m[2]!.toLowerCase() == 'have' ? 'has' : "doesn't";
        return '${m[1]} $verb';
      },
      'With he, she or it, use "has" and "doesn\'t".',
      'he, she বা it-এর সাথে "has" ও "doesn\'t" বসে।',
    ),
    _Rule(
      r"\b(did not|didn't) +([A-Za-z]+)\b",
      (m, _) {
        final base = _pastToBase[m[2]!.toLowerCase()];
        return base == null ? null : '${m[1]} $base';
      },
      'After "did not", use the base verb.',
      '"did not"-এর পরে verb-এর মূল রূপ বসে।',
    ),
    _Rule(
      r'\bmore +(better|worse|easier|bigger|faster|cheaper)\b',
      (m, _) => m[1],
      'This word is already comparative; do not add "more".',
      'শব্দটি আগে থেকেই comparative, তাই "more" লাগে না।',
    ),
    _Rule(
      r'\bdiscuss(es|ed|ing)? +about\b',
      (m, _) => 'discuss${m[1] ?? ''}',
      '"Discuss" is not followed by "about".',
      '"Discuss"-এর পরে "about" বসে না।',
    ),
    _Rule(
      r'\b(return|returned|reply|replied) +back\b',
      (m, _) => m[1],
      '"Back" repeats the meaning.',
      '"Back" যোগ করলে অর্থের পুনরাবৃত্তি হয়।',
    ),
    _Rule(
      r'\b(could|should|would|must) +of\b',
      (m, _) => '${m[1]} have',
      'Write "have", not "of".',
      '"of" নয়, "have" লিখুন।',
    ),
    _Rule(
      r'\b(people) +(is|was)\b',
      (m, _) => '${m[1]} ${m[2]!.toLowerCase() == 'is' ? 'are' : 'were'}',
      '"People" is plural.',
      '"People" বহুবচন।',
    ),
    _Rule(
      r'\byour +welcome\b',
      (m, _) => _matchCase(m[0]!, "you're welcome"),
      '"You\'re" means "you are".',
      '"You\'re" মানে "you are"।',
    ),
    _Rule(
      r'\b[A-Za-z]+\b',
      (m, _) => _lookUp(m, _misspellings),
      'Check the spelling.',
      'বানানটি দেখুন।',
    ),
    _Rule(
      r'\b[A-Za-z]+\b',
      (m, _) => _lookUp(m, _uncountable),
      'This noun is uncountable, so it has no plural.',
      'এই noun-টি uncountable, তাই এর বহুবচন হয় না।',
    ),
    _Rule(
      r'(?:^|[.!?]\s+)([a-z])',
      (m, text) {
        // "e.g. this" or "3 p.m. today" does not start a sentence.
        final before = text.substring(0, m.start);
        if (RegExp(r'\b(e\.g|i\.e|a\.m|p\.m|etc|vs)$').hasMatch(before)) {
          return null;
        }
        final whole = m[0]!;
        return whole.substring(0, whole.length - 1) + m[1]!.toUpperCase();
      },
      'Start a sentence with a capital letter.',
      'বাক্য বড় হাতের অক্ষর দিয়ে শুরু করুন।',
      caseSensitive: true,
    ),
  ];

  @override
  List<WritingIssue> check(String text) {
    final found = <WritingIssue>[];
    for (final rule in _rules) {
      final pattern = RegExp(rule.pattern, caseSensitive: rule.caseSensitive);
      for (final match in pattern.allMatches(text)) {
        final fixed = rule.fix(match, text);
        if (fixed == null || fixed == match[0]) continue;
        final overlaps = found.any(
          (issue) => match.start < issue.end && issue.start < match.end,
        );
        if (overlaps) continue;
        found.add(
          WritingIssue(
            start: match.start,
            end: match.end,
            suggestion: fixed,
            explanation: LocalizedText(en: rule.en, bn: rule.bn),
          ),
        );
      }
    }
    // A final sentence without closing punctuation. Only the last line counts,
    // so a short line such as a name under an email is left alone.
    final trimmed = text.trimRight();
    if (trimmed.split('\n').last.trim().split(RegExp(r'\s+')).length > 3 &&
        RegExp(r'[A-Za-z0-9]$').hasMatch(trimmed) &&
        !found.any((issue) => issue.end == trimmed.length)) {
      found.add(
        WritingIssue(
          start: trimmed.length,
          end: trimmed.length,
          suggestion: '.',
          explanation: const LocalizedText(
            en: 'End the sentence with punctuation.',
            bn: 'বাক্যের শেষে যতিচিহ্ন দিন।',
          ),
        ),
      );
    }
    return found..sort((a, b) => a.start.compareTo(b.start));
  }

  /// [text] with every suggestion applied.
  static String apply(String text, List<WritingIssue> issues) {
    var result = text;
    for (final issue in issues.reversed) {
      result = result.replaceRange(issue.start, issue.end, issue.suggestion);
    }
    return result;
  }
}

int wordCount(String text) => RegExp(r"[A-Za-z0-9']+").allMatches(text).length;
