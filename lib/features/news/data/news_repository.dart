import 'dart:async';
import 'dart:io';

import 'package:fluentpath/features/news/domain/news_models.dart';
import 'package:fluentpath/features/news/domain/news_parsing.dart';
import 'package:fluentpath/features/online_lookup/data/http_online_dictionary.dart';
import 'package:xml/xml.dart';

/// The news could not be loaded.
class NewsFailure implements Exception {
  const NewsFailure({required this.offline});

  /// No connection, as opposed to a publisher that did not answer properly.
  final bool offline;
}

const String _agent =
    'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 (KHTML, like Gecko) '
    'Mobile Safari/537.36 FluentPath';

Future<HttpReply> _fetchPage(Uri uri) =>
    fetchOverHttps(uri, userAgent: _agent, maxBytes: 3 * 1024 * 1024);

/// Reads the publishers' public feeds and article pages. Nothing is stored on
/// the phone: answers are kept in memory while the app runs.
class NewsRepository {
  NewsRepository({this._fetch = _fetchPage, DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  static const Duration _feedLife = Duration(minutes: 10);
  static const int _maxCachedTexts = 20;

  final HttpFetch _fetch;
  final DateTime Function() _now;
  final Map<String, ({DateTime at, List<NewsArticle> articles})> _feeds = {};
  final Map<Uri, NewsText> _texts = {};

  /// Newest first. Throws [NewsFailure].
  Future<List<NewsArticle>> articles(
    NewsSource source, {
    bool refresh = false,
  }) async {
    final kept = _feeds[source.id];
    if (!refresh && kept != null && _now().difference(kept.at) < _feedLife) {
      return kept.articles;
    }
    final reply = await _get(source.feed);
    if (reply.status != 200) throw const NewsFailure(offline: false);
    final List<NewsArticle> articles;
    try {
      articles = parseFeed(reply.body, source);
    } on XmlException {
      // Not a feed, for example a Wi-Fi sign-in page.
      throw const NewsFailure(offline: false);
    }
    if (articles.isEmpty) throw const NewsFailure(offline: false);
    _feeds[source.id] = (at: _now(), articles: articles);
    return articles;
  }

  /// The text to read. Falls back to what the feed holds when the page cannot
  /// be read. Throws [NewsFailure] when there is nothing to show.
  Future<NewsText> text(NewsArticle article) async {
    final kept = _texts[article.link];
    if (kept != null) return kept;
    List<String> paragraphs = const [];
    NewsFailure? failure;
    try {
      final reply = await _get(article.link);
      if (reply.status == 200) paragraphs = parseArticlePage(reply.body);
    } on NewsFailure catch (error) {
      failure = error;
    } catch (_) {
      // A page that is too large or not readable: use the feed text.
    }
    final NewsText text;
    if (paragraphs.isNotEmpty) {
      text = NewsText(paragraphs: paragraphs, complete: true);
    } else if (article.feedParagraphs.isNotEmpty) {
      text = NewsText(paragraphs: article.feedParagraphs, complete: false);
    } else {
      throw failure ?? const NewsFailure(offline: false);
    }
    if (_texts.length >= _maxCachedTexts) _texts.remove(_texts.keys.first);
    return _texts[article.link] = text;
  }

  Future<HttpReply> _get(Uri uri) async {
    try {
      return await _fetch(uri);
    } on IOException {
      throw const NewsFailure(offline: true);
    } on TimeoutException {
      throw const NewsFailure(offline: true);
    } catch (_) {
      throw const NewsFailure(offline: false);
    }
  }
}
