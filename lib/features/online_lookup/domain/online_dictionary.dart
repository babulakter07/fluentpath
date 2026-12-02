/// Looking up a word that is not in the app's own dictionary.
library;

class OnlineDefinition {
  const OnlineDefinition(this.text, {this.example});

  final String text;
  final String? example;
}

class OnlineMeaning {
  const OnlineMeaning(this.partOfSpeech, this.definitions);

  final String partOfSpeech;
  final List<OnlineDefinition> definitions;
}

/// A real sentence that uses the word, with its Bangla translation.
class ExampleSentence {
  const ExampleSentence(this.english, this.bangla);

  final String english;
  final String bangla;
}

class OnlineWord {
  const OnlineWord({
    required this.english,
    this.phonetic,
    this.bangla,
    this.meanings = const [],
    this.examples = const [],
    this.partial = false,
  });

  /// One of the services failed, so part of the answer is missing.
  final bool partial;

  final String english;
  final String? phonetic;

  /// From machine translation when the learner searched in English.
  final String? bangla;

  /// Empty when only a translation was found.
  final List<OnlineMeaning> meanings;

  /// Sentences that show how to use the word. May be empty when none were found
  /// or the service did not answer; that does not make the result [partial].
  final List<ExampleSentence> examples;
}

sealed class LookupOutcome {
  const LookupOutcome();
}

class LookupFound extends LookupOutcome {
  const LookupFound(this.word);

  final OnlineWord word;
}

/// The services answered and do not know the word.
class LookupNotFound extends LookupOutcome {
  const LookupNotFound();
}

/// No connection.
class LookupOffline extends LookupOutcome {
  const LookupOffline();
}

/// Connected, but a service failed or its daily limit is used up.
class LookupUnavailable extends LookupOutcome {
  const LookupUnavailable();
}

abstract interface class OnlineDictionary {
  /// [term] must come from [searchableTerm]. Never throws.
  Future<LookupOutcome> lookUp(String term);
}

const int _maxTermLength = 60;
const int _maxTermWords = 5;

final RegExp _bangla = RegExp(r'[\u0980-\u09FF]');
final RegExp _word = RegExp(
  r"^(?:[A-Za-z]|[\u0980-\u09FF])(?:[A-Za-z'’ -]|[\u0980-\u09FF\u200C\u200D])*$",
);

bool isBangla(String text) => _bangla.hasMatch(text);

/// [raw] tidied for sending to an online service, or null if it must not be
/// sent. Only a word or short phrase leaves the phone: not numbers, addresses
/// or longer text, which could be personal.
String? searchableTerm(String raw) {
  final term = raw
      .trim()
      .replaceAll(RegExp(r'[.?!,;:।"“”]+$'), '')
      .replaceAll(RegExp(r'\s+'), ' ');
  if (term.length < 2 || term.length > _maxTermLength) return null;
  if (!_word.hasMatch(term)) return null;
  if (term.split(' ').length > _maxTermWords) return null;
  return term.toLowerCase();
}

/// A question for a search engine or an assistant.
String lookupQuestion(String term) => isBangla(term)
    ? 'What is the English for the Bangla "$term"? Give the pronunciation and '
          'three example sentences.'
    : 'Explain the English word or phrase "$term": the meaning in Bangla, a '
          'simple English meaning, the pronunciation and three example '
          'sentences.';

Uri googleSearchUri(String term) => Uri.https('www.google.com', '/search', {
  'q': isBangla(term) ? '$term meaning in English' : '$term meaning in Bangla',
});

Uri chatGptUri(String term) =>
    Uri.https('chatgpt.com', '/', {'q': lookupQuestion(term)});

/// Gemini's website has no way to fill in a question, so it is copied instead.
final Uri geminiUri = Uri.https('gemini.google.com', '/app');
