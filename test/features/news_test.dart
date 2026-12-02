import 'dart:convert';
import 'dart:io';

import 'package:fluentpath/features/news/data/news_repository.dart';
import 'package:fluentpath/features/news/data/sentence_translator.dart';
import 'package:fluentpath/features/news/domain/news_models.dart';
import 'package:fluentpath/features/news/domain/news_parsing.dart';
import 'package:fluentpath/features/online_lookup/data/http_online_dictionary.dart';
import 'package:flutter_test/flutter_test.dart';

final _source = newsSources.first;

const _feed = '''<?xml version="1.0"?>
<rss version="2.0" xmlns:content="http://purl.org/rss/1.0/modules/content/"
     xmlns:media="http://search.yahoo.com/mrss/">
  <channel>
    <item>
      <title>Older story</title>
      <link>http://news.example/older</link>
      <description>Short.</description>
      <pubDate>Mon, 01 Dec 2026 08:00:00 GMT</pubDate>
    </item>
    <item>
      <title><a href="/x">Newer &amp; better story</a></title>
      <link>https://news.example/newer</link>
      <description><![CDATA[<p>The government said it would act.</p>]]></description>
      <media:thumbnail url="https://news.example/a.jpg"/>
      <pubDate>Wed, 02 Dec 26 15:35:47 +0600</pubDate>
    </item>
    <item>
      <title>Photos of the day</title>
      <link>https://news.example/photo/abc</link>
    </item>
    <item><title>No link</title></item>
  </channel>
</rss>''';

String _page(List<String> paragraphs) =>
    '<html><body><nav><p>Menu menu menu menu menu menu menu menu menu menu '
    'menu menu</p></nav><article>'
    '${paragraphs.map((p) => '<p>$p</p>').join()}'
    '<p>Copyright: Any unauthorized use of this content is prohibited by law.</p>'
    '</article></body></html>';

final _longParagraphs = [
  for (var i = 0; i < 5; i++)
    'Paragraph number $i is a sentence long enough to be treated as the '
        'story text of the news article.',
];

void main() {
  group('feed', () {
    test('keeps stories, newest first, and tidies them', () {
      final articles = parseFeed(_feed, _source);

      expect(articles.map((a) => a.title), [
        'Newer & better story',
        'Older story',
      ]);
      final newest = articles.first;
      expect(newest.link.toString(), 'https://news.example/newer');
      expect(newest.summary, 'The government said it would act.');
      expect(newest.imageUrl.toString(), 'https://news.example/a.jpg');
      // Plain http links are upgraded to https.
      expect(articles.last.link.scheme, 'https');
    });

    test('a page that is not a feed is rejected', () {
      expect(
        () => parseFeed('<html><body>Sign in to Wi-Fi', _source),
        throwsA(anything),
      );
    });

    test('reads the date formats feeds use', () {
      expect(
        parseNewsDate('Wed, 02 Dec 26 15:35:47 +0600'),
        DateTime.utc(2026, 12, 2, 9, 35, 47),
      );
      expect(
        parseNewsDate('Wed, 02 Dec 2026 10:15:26 GMT'),
        DateTime.utc(2026, 12, 2, 10, 15, 26),
      );
      expect(
        parseNewsDate('Wed, 02 Dec 2026 05:00:00 -0500'),
        DateTime.utc(2026, 12, 2, 10),
      );
      expect(parseNewsDate('yesterday'), isNull);
    });
  });

  group('article page', () {
    test('takes the story and leaves menus and notices', () {
      final paragraphs = parseArticlePage(_page(_longParagraphs));
      expect(paragraphs, _longParagraphs);
    });

    test('a page without a story gives nothing', () {
      expect(parseArticlePage('<html><body><p>Hi</p></body></html>'), isEmpty);
    });
  });

  group('sentence of a word', () {
    const paragraph =
        'The minister spoke first. "Prices are rising," he said. '
        'Governments must act.';

    test('finds the whole sentence', () {
      expect(
        sentenceWith(paragraph, 'rising'),
        '"Prices are rising," he said.',
      );
      expect(sentenceWith(paragraph, 'Governments'), 'Governments must act.');
    });

    test('matches whole words only, ignoring case', () {
      expect(sentenceWith(paragraph, 'MINISTER'), startsWith('The minister'));
      expect(sentenceWith(paragraph, 'act'), 'Governments must act.');
      expect(sentenceWith(paragraph, 'price'), isNull);
    });
  });

  group('repository', () {
    NewsRepository repository(
      Map<String, HttpReply> web, {
      List<Uri>? asked,
      DateTime Function()? clock,
    }) => NewsRepository(
      clock: clock,
      fetch: (uri) async {
        asked?.add(uri);
        return web[uri.toString()] ?? (throw const SocketException('offline'));
      },
    );

    test('reuses a feed for ten minutes, unless refreshed', () async {
      var now = DateTime.utc(2026, 12, 2, 10);
      final asked = <Uri>[];
      final repo = repository(
        {_source.feed.toString(): (status: 200, body: _feed)},
        asked: asked,
        clock: () => now,
      );

      await repo.articles(_source);
      await repo.articles(_source);
      expect(asked, hasLength(1));

      await repo.articles(_source, refresh: true);
      expect(asked, hasLength(2));

      now = now.add(const Duration(minutes: 11));
      await repo.articles(_source);
      expect(asked, hasLength(3));
    });

    test('tells offline from a publisher that fails', () async {
      await expectLater(
        repository({}).articles(_source),
        throwsA(isA<NewsFailure>().having((e) => e.offline, 'offline', true)),
      );
      await expectLater(
        repository({_source.feed.toString(): (status: 500, body: '')})
            .articles(_source),
        throwsA(isA<NewsFailure>().having((e) => e.offline, 'offline', false)),
      );
      await expectLater(
        repository({_source.feed.toString(): (status: 200, body: 'not a feed')})
            .articles(_source),
        throwsA(isA<NewsFailure>()),
      );
    });

    test('reads the whole page, or falls back to the feed text', () async {
      final article = (await repository({
        _source.feed.toString(): (status: 200, body: _feed),
      }).articles(_source)).first;

      final full = await repository({
        article.link.toString(): (status: 200, body: _page(_longParagraphs)),
      }).text(article);
      expect(full.complete, isTrue);
      expect(full.paragraphs, _longParagraphs);

      final partial = await repository({
        article.link.toString(): (status: 404, body: ''),
      }).text(article);
      expect(partial.complete, isFalse);
      expect(partial.paragraphs, ['The government said it would act.']);

      // No page and no feed text: there is nothing to show.
      final bare = NewsArticle(source: _source, title: 'Bare', link: _bare);
      await expectLater(repository({}).text(bare), throwsA(isA<NewsFailure>()));
    });
  });

  group('sentence translation', () {
    String reply(String text, {Object status = 200}) => jsonEncode({
      'responseData': {'translatedText': text},
      'responseStatus': status,
    });

    SentenceTranslator translator(HttpReply? answer) => SentenceTranslator(
      fetch: (uri) async => answer ?? (throw const SocketException('offline')),
    );

    test('gives the Bangla text', () async {
      final result = await translator((
        status: 200,
        body: reply('সরকার ব্যবস্থা নেবে।'),
      )).toBangla('The government will act.');
      expect(result, isA<SentenceTranslated>());
      expect((result as SentenceTranslated).bangla, 'সরকার ব্যবস্থা নেবে।');
    });

    test('says when offline or unavailable', () async {
      expect(
        await translator(null).toBangla('Hello there.'),
        isA<SentenceOffline>(),
      );
      expect(
        await translator((
          status: 200,
          body: reply('MYMEMORY WARNING: used all limits', status: 429),
        )).toBangla('Hello there.'),
        isA<SentenceUnavailable>(),
      );
      // An answer still in English is not a translation.
      expect(
        await translator((status: 200, body: reply('Hello there.')))
            .toBangla('Hello there.'),
        isA<SentenceUnavailable>(),
      );
    });

    test('long text is never sent', () async {
      var sent = false;
      final long = SentenceTranslator(
        fetch: (uri) async {
          sent = true;
          return (status: 200, body: reply('সরকার'));
        },
      );
      expect(await long.toBangla('word ' * 200), isA<SentenceUnavailable>());
      expect(sent, isFalse);
    });
  });
}

final Uri _bare = Uri.https('news.example', '/bare');
