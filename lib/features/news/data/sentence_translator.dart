import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fluentpath/features/online_lookup/data/http_online_dictionary.dart';
import 'package:fluentpath/features/online_lookup/domain/online_dictionary.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Longest text MyMemory accepts in one request.
const int maxTranslatedLength = 450;

sealed class SentenceResult {
  const SentenceResult();
}

class SentenceTranslated extends SentenceResult {
  const SentenceTranslated(this.bangla);

  final String bangla;
}

/// No connection.
class SentenceOffline extends SentenceResult {
  const SentenceOffline();
}

/// A service failure, its daily limit, or a sentence that is too long.
class SentenceUnavailable extends SentenceResult {
  const SentenceUnavailable();
}

/// Translates one sentence the learner chose from a news article. The
/// sentence leaves the phone only when the learner asks for it.
class SentenceTranslator {
  SentenceTranslator({this._fetch = fetchOverHttps});

  final HttpFetch _fetch;

  Future<SentenceResult> toBangla(String sentence) async {
    final text = sentence.trim();
    if (text.isEmpty || text.length > maxTranslatedLength) {
      return const SentenceUnavailable();
    }
    try {
      final reply = await _fetch(
        Uri.https('api.mymemory.translated.net', '/get', {
          'q': text,
          'langpair': 'en|bn',
        }),
      );
      if (reply.status != 200) return const SentenceUnavailable();
      final body = jsonDecode(reply.body) as Map<String, Object?>;
      if ('${body['responseStatus']}' != '200' ||
          body['quotaFinished'] == true) {
        return const SentenceUnavailable();
      }
      final data = body['responseData']! as Map<String, Object?>;
      final translated = (data['translatedText'] as String?)?.trim() ?? '';
      if (translated.isEmpty ||
          translated.startsWith('MYMEMORY WARNING') ||
          !isBangla(translated)) {
        return const SentenceUnavailable();
      }
      return SentenceTranslated(translated);
    } on FormatException {
      return const SentenceUnavailable();
    } on IOException {
      return const SentenceOffline();
    } on TimeoutException {
      return const SentenceOffline();
    } on Exception {
      return const SentenceUnavailable();
    }
  }
}

final sentenceTranslatorProvider = Provider<SentenceTranslator>(
  (ref) => SentenceTranslator(),
);
