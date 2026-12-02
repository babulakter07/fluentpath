import 'dart:convert';
import 'dart:io';

import 'package:fluentpath/features/online_lookup/data/http_online_dictionary.dart';
import 'package:fluentpath/features/online_lookup/domain/online_dictionary.dart';
import 'package:flutter_test/flutter_test.dart';

const _definition =
    '[{"word":"serendipity","phonetics":[{"text":"/s/"}],"meanings":'
    '[{"partOfSpeech":"noun","definitions":'
    '[{"definition":"A lucky find.","example":"Pure serendipity."}]}]}]';

String _sentence(String english, String? bangla) => jsonEncode({
  'text': english,
  'translations': [
    [
      if (bangla != null) {'lang': 'ben', 'text': bangla},
    ],
    <Object>[],
  ],
});

final String _tatoeba =
    '{"results":[${_sentence('What serendipity!', 'কী দৈবযোগ!')},'
    '${_sentence('Serendipity is rude shit.', 'অশোভন')},'
    '${_sentence('No translation here.', null)}]}';

String _translation(String text, {Object status = 200}) => jsonEncode({
  'responseData': {'translatedText': text},
  'responseStatus': status,
});

/// Answers the two services separately and counts the requests.
class _Web {
  _Web({this.dictionary, this.translation, this.examples});

  HttpReply? dictionary;
  HttpReply? translation;
  HttpReply? examples;
  final List<Uri> requests = [];

  Future<HttpReply> fetch(Uri uri) async {
    requests.add(uri);
    final reply = switch (uri.host) {
      'api.dictionaryapi.dev' => dictionary,
      'tatoeba.org' => examples,
      _ => translation,
    };
    if (reply == null) throw const SocketException('no network');
    return reply;
  }
}

void main() {
  _examplesDoNotMatter();
  group('which text may be sent', () {
    test('words and short phrases', () {
      expect(searchableTerm('  Serendipity. '), 'serendipity');
      expect(searchableTerm('give   up'), 'give up');
      expect(searchableTerm("o'clock"), "o'clock");
      expect(searchableTerm('well-known'), 'well-known');
      expect(searchableTerm('বিশ্বাস'), 'বিশ্বাস');
    });

    test('nothing that could be personal or is not a word', () {
      for (final text in [
        '',
        'a',
        '01712345678',
        'someone@example.com',
        'https://example.com',
        'room 12',
        'my password is very secret indeed ok',
        'a' * 61,
      ]) {
        expect(searchableTerm(text), isNull, reason: text);
      }
    });
  });

  test('a word gives its definition and Bangla meaning', () async {
    final web = _Web(
      dictionary: (status: 200, body: _definition),
      translation: (status: 200, body: _translation('দৈবযোগ')),
      examples: (status: 200, body: _tatoeba),
    );
    final dictionary = HttpOnlineDictionary(fetch: web.fetch);

    final word = (await dictionary.lookUp('serendipity') as LookupFound).word;

    expect(word.bangla, 'দৈবযোগ');
    expect(word.phonetic, '/s/');
    expect(word.meanings.single.partOfSpeech, 'noun');
    expect(word.meanings.single.definitions.single.text, 'A lucky find.');
    // Rude sentences and sentences without Bangla are left out.
    expect(word.examples.map((e) => e.english), ['What serendipity!']);
    expect(word.examples.single.bangla, 'কী দৈবযোগ!');
    expect(web.requests.every((uri) => uri.scheme == 'https'), isTrue);
    await dictionary.lookUp('serendipity');
    expect(web.requests, hasLength(3), reason: 'the answer is kept');
  });

  test('a Bangla word is translated, then defined in English', () async {
    final web = _Web(
      dictionary: (status: 200, body: _definition),
      translation: (status: 200, body: _translation('Serendipity')),
    );

    final word = (await HttpOnlineDictionary(
      fetch: web.fetch,
    ).lookUp('দৈবযোগ') as LookupFound).word;

    expect(word.bangla, 'দৈবযোগ');
    expect(word.english, 'serendipity');
    expect(web.requests.first.queryParameters['langpair'], 'bn|en');
  });

  test('without a connection it says offline and tries again later', () async {
    final web = _Web();
    final dictionary = HttpOnlineDictionary(fetch: web.fetch);

    expect(await dictionary.lookUp('serendipity'), isA<LookupOffline>());

    web.dictionary = (status: 200, body: _definition);
    web.translation = (status: 200, body: _translation('দৈবযোগ'));
    expect(await dictionary.lookUp('serendipity'), isA<LookupFound>());
  });

  test('half a result says so and is fetched again', () async {
    final web = _Web(translation: (status: 200, body: _translation('দৈবযোগ')))
      ..dictionary = (status: 500, body: '');
    final dictionary = HttpOnlineDictionary(fetch: web.fetch);

    final first = await dictionary.lookUp('serendipity') as LookupFound;
    expect(first.word.partial, isTrue);

    web.dictionary = (status: 200, body: _definition);
    final second = await dictionary.lookUp('serendipity') as LookupFound;
    expect(second.word.partial, isFalse);
    expect(second.word.meanings, isNotEmpty);
  });

  test('an unknown word is reported as not found', () async {
    final web = _Web(
      dictionary: (status: 404, body: '{}'),
      // Unknown words come back unchanged.
      translation: (status: 200, body: _translation('zzqxv')),
    );

    expect(
      await HttpOnlineDictionary(fetch: web.fetch).lookUp('zzqxv'),
      isA<LookupNotFound>(),
    );
  });

  test('a used-up limit or a broken reply is not shown as a meaning', () async {
    for (final reply in <HttpReply>[
      (status: 200, body: _translation('LIMIT', status: '429')),
      (status: 200, body: _translation('MYMEMORY WARNING: limit')),
      (status: 200, body: '<html>Sign in to this Wi-Fi</html>'),
      (status: 500, body: ''),
    ]) {
      final web = _Web(dictionary: reply, translation: reply);
      expect(
        await HttpOnlineDictionary(fetch: web.fetch).lookUp('serendipity'),
        isA<LookupUnavailable>(),
        reason: reply.body,
      );
    }
  });

  test('links carry the searched word', () {
    expect(
      googleSearchUri('give up').queryParameters['q'],
      'give up meaning in Bangla',
    );
    expect(chatGptUri('give up').queryParameters['q'], contains('"give up"'));
    expect(geminiUri.host, 'gemini.google.com');
  });
}

void _examplesDoNotMatter() {
  test('a missing examples service does not make the answer partial', () async {
    final web = _Web(
      dictionary: (status: 200, body: _definition),
      translation: (status: 200, body: _translation('দৈবযোগ')),
    );

    final word = (await HttpOnlineDictionary(
      fetch: web.fetch,
    ).lookUp('serendipity') as LookupFound).word;

    expect(word.examples, isEmpty);
    expect(word.partial, isFalse);
  });
}
