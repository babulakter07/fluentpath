import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fluentpath/features/online_lookup/domain/online_dictionary.dart';

typedef HttpReply = ({int status, String body});

/// Fetches one page. Throws if there is no connection.
typedef HttpFetch = Future<HttpReply> Function(Uri uri);

const Duration _timeout = Duration(seconds: 10);
const int _maxBytes = 1024 * 1024;

Future<HttpReply> fetchOverHttps(
  Uri uri, {
  String? userAgent,
  int maxBytes = _maxBytes,
}) async {
  final client = HttpClient()..connectionTimeout = _timeout;
  if (userAgent != null) client.userAgent = userAgent;
  try {
    return await () async {
      final request = await client.getUrl(uri);
      final response = await request.close();
      final bytes = <int>[];
      await for (final chunk in response) {
        bytes.addAll(chunk);
        if (bytes.length > maxBytes) {
          throw const FormatException('reply is too large');
        }
      }
      return (
        status: response.statusCode,
        body: utf8.decode(bytes, allowMalformed: true),
      );
    }().timeout(_timeout);
  } finally {
    client.close(force: true);
  }
}

/// Free services that need no key, so no secret ships inside the app:
/// English definitions from the Free Dictionary API (Wiktionary data) and
/// Bangla from MyMemory machine translation.
class HttpOnlineDictionary implements OnlineDictionary {
  HttpOnlineDictionary({this._fetch = fetchOverHttps});

  static const int _maxCached = 50;
  static const int _maxParts = 3;
  static const int _maxDefinitions = 3;
  static const int _maxExamples = 4;

  final HttpFetch _fetch;

  /// Answers kept while the app runs. Failures are not kept.
  final Map<String, LookupOutcome> _cache = {};

  @override
  Future<LookupOutcome> lookUp(String term) async {
    final cached = _cache[term];
    if (cached != null) return cached;
    final outcome = isBangla(term)
        ? await _fromBangla(term)
        : await _fromEnglish(term);
    final complete = switch (outcome) {
      LookupFound(:final word) => !word.partial,
      LookupNotFound() => true,
      _ => false,
    };
    if (complete) {
      if (_cache.length >= _maxCached) _cache.remove(_cache.keys.first);
      _cache[term] = outcome;
    }
    return outcome;
  }

  Future<LookupOutcome> _fromEnglish(String term) async {
    final (definition, translation, examples) = await (
      _define(term),
      _translate(term, 'en|bn'),
      _examples(term),
    ).wait;
    final entry = definition.value;
    final bangla = translation.value;
    if (entry != null || bangla != null) {
      return LookupFound(
        OnlineWord(
          english: entry?.english ?? term,
          phonetic: entry?.phonetic,
          bangla: bangla,
          meanings: entry?.meanings ?? const [],
          examples: examples.value ?? const [],
          partial: definition.problem != null || translation.problem != null,
        ),
      );
    }
    return _failure([definition.problem, translation.problem]);
  }

  Future<LookupOutcome> _fromBangla(String term) async {
    final translation = await _translate(term, 'bn|en');
    final english = translation.value;
    if (english == null) return _failure([translation.problem]);
    final definition = await _define(english.toLowerCase());
    final entry = definition.value;
    return LookupFound(
      OnlineWord(
        english: entry?.english ?? english,
        phonetic: entry?.phonetic,
        bangla: term,
        meanings: entry?.meanings ?? const [],
        partial: definition.problem != null,
      ),
    );
  }

  LookupOutcome _failure(List<_Problem?> problems) {
    if (problems.contains(_Problem.offline)) return const LookupOffline();
    if (problems.contains(_Problem.service)) return const LookupUnavailable();
    return const LookupNotFound();
  }

  /// Runs a request, turning every failure into a [_Problem].
  Future<_Answer<T>> _ask<T>(
    Uri uri,
    _Answer<T> Function(HttpReply reply) read,
  ) async {
    final HttpReply reply;
    try {
      reply = await _fetch(uri);
    } on IOException {
      return _Answer.failed(_Problem.offline);
    } on TimeoutException {
      return _Answer.failed(_Problem.offline);
    } catch (_) {
      return _Answer.failed(_Problem.service);
    }
    try {
      return read(reply);
    } catch (_) {
      // Not the expected shape, for example a Wi-Fi sign-in page.
      return _Answer.failed(_Problem.service);
    }
  }

  Future<_Answer<OnlineWord>> _define(String term) => _ask(
    Uri(
      scheme: 'https',
      host: 'api.dictionaryapi.dev',
      pathSegments: ['api', 'v2', 'entries', 'en', term],
    ),
    (reply) {
      if (reply.status == 404) return _Answer.empty();
      if (reply.status != 200) return _Answer.failed(_Problem.service);
      final entries = (jsonDecode(reply.body) as List<Object?>)
          .cast<Map<String, Object?>>();
      final meanings = <OnlineMeaning>[];
      for (final entry in entries) {
        for (final meaning
            in (entry['meanings'] as List<Object?>? ?? const [])
                .cast<Map<String, Object?>>()) {
          if (meanings.length == _maxParts) break;
          final definitions = [
            for (final item
                in (meaning['definitions'] as List<Object?>? ?? const [])
                    .cast<Map<String, Object?>>()
                    .take(_maxDefinitions))
              if (_text(item['definition']) case final text?)
                OnlineDefinition(text, example: _text(item['example'])),
          ];
          if (definitions.isNotEmpty) {
            meanings.add(
              OnlineMeaning(_text(meaning['partOfSpeech']) ?? '', definitions),
            );
          }
        }
      }
      if (meanings.isEmpty) return _Answer.empty();
      final first = entries.first;
      final phonetics = [
        _text(first['phonetic']),
        for (final item
            in (first['phonetics'] as List<Object?>? ?? const [])
                .cast<Map<String, Object?>>())
          _text(item['text']),
      ];
      return _Answer(
        OnlineWord(
          english: _text(first['word']) ?? term,
          phonetic: phonetics.nonNulls.firstOrNull,
          meanings: meanings,
        ),
      );
    },
  );

  Future<_Answer<String>> _translate(String term, String languages) => _ask(
    Uri.https('api.mymemory.translated.net', '/get', {
      'q': term,
      'langpair': languages,
    }),
    (reply) {
      if (reply.status != 200) return _Answer.failed(_Problem.service);
      final body = jsonDecode(reply.body) as Map<String, Object?>;
      // The daily limit is reported inside a successful reply.
      if ('${body['responseStatus']}' != '200' ||
          body['quotaFinished'] == true) {
        return _Answer.failed(_Problem.service);
      }
      final data = body['responseData']! as Map<String, Object?>;
      final text = _text(data['translatedText']);
      if (text == null || text.startsWith('MYMEMORY WARNING')) {
        return _Answer.failed(_Problem.service);
      }
      // Unknown words come back unchanged, in the wrong script.
      final translated = isBangla(text) == languages.endsWith('bn');
      return translated ? _Answer(text) : _Answer.empty();
    },
  );

  /// Short sentences with a Bangla translation, from Tatoeba (CC BY 2.0 FR).
  Future<_Answer<List<ExampleSentence>>> _examples(String term) => _ask(
    Uri.https('tatoeba.org', '/en/api_v0/search', {
      'from': 'eng',
      'to': 'ben',
      'query': term,
      'orphans': 'no',
      'unapproved': 'no',
      'sort': 'words',
    }),
    (reply) {
      if (reply.status != 200) return _Answer.failed(_Problem.service);
      final body = jsonDecode(reply.body) as Map<String, Object?>;
      final examples = <ExampleSentence>[];
      for (final result
          in (body['results'] as List<Object?>? ?? const [])
              .cast<Map<String, Object?>>()) {
        final english = _text(result['text']);
        if (english == null ||
            english.length > 120 ||
            _unsuitable.hasMatch(english)) {
          continue;
        }
        String? bangla;
        for (final group in (result['translations'] as List<Object?>? ?? [])) {
          for (final item
              in (group as List<Object?>).cast<Map<String, Object?>>()) {
            if (item['lang'] == 'ben') bangla ??= _text(item['text']);
          }
        }
        if (bangla == null) continue;
        examples.add(ExampleSentence(english, bangla));
        if (examples.length == _maxExamples) break;
      }
      return examples.isEmpty ? _Answer.empty() : _Answer(examples);
    },
  );

  static String? _text(Object? value) {
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty ? null : text;
  }
}

/// Tatoeba sentences are written by volunteers, so rude ones are left out of a
/// learning app.
final RegExp _unsuitable = RegExp(
  r'\b(shit|fuck\w*|bitch\w*|bastard|asshole|dick|cock|pussy|slut|whore|'
  r'porn\w*|rape\w*|sex\w*|nigg\w*|cunt|damn|crap)\b',
  caseSensitive: false,
);

enum _Problem { offline, service }

/// A value, nothing known, or a problem.
class _Answer<T> {
  _Answer(this.value) : problem = null;
  _Answer.empty() : value = null, problem = null;
  _Answer.failed(this.problem) : value = null;

  final T? value;
  final _Problem? problem;
}
