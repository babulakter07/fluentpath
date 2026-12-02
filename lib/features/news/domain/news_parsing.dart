import 'package:fluentpath/features/news/domain/news_models.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html;
import 'package:xml/xml.dart';

const int maxArticlesPerFeed = 30;
const int _minParagraph = 40;
const int _maxParagraphs = 80;

/// Lines that are page furniture, not the story.
final RegExp _boilerplate = RegExp(
  r'copyright|all rights reserved|unauthori[sz]ed use|subscribe|newsletter|'
  r'sign up|cookie|privacy policy|follow us|advertisement|read more:|'
  r'click here|download the app|©',
  caseSensitive: false,
);

/// The articles in an RSS 2.0 feed, newest first. Throws [XmlException] if
/// [body] is not a feed.
List<NewsArticle> parseFeed(String body, NewsSource source) {
  final document = XmlDocument.parse(body.replaceFirst('﻿', '').trim());
  final articles = <NewsArticle>[];
  for (final item in document.findAllElements('item')) {
    final title = _clean(_child(item, 'title'));
    final link = Uri.tryParse(_child(item, 'link').trim());
    if (title.isEmpty || link == null || !link.hasAuthority) continue;
    if (link.scheme != 'https' && link.scheme != 'http') continue;
    // Photo and video pages have no text to read.
    if (RegExp('/(photo|video|videos|gallery)/').hasMatch(link.path)) continue;
    final encoded = _child(item, 'content:encoded');
    final fromFeed = _paragraphsOf(
      encoded.isNotEmpty ? encoded : _child(item, 'description'),
    );
    articles.add(
      NewsArticle(
        source: source,
        title: title,
        link: link.replace(scheme: 'https'),
        summary: fromFeed.isEmpty ? null : _short(fromFeed.first),
        published: parseNewsDate(_child(item, 'pubDate')),
        imageUrl: _image(item),
        feedParagraphs: fromFeed,
      ),
    );
  }
  articles.sort((a, b) {
    final x = a.published, y = b.published;
    if (x == null && y == null) return 0;
    if (x == null) return 1;
    if (y == null) return -1;
    return y.compareTo(x);
  });
  return articles.take(maxArticlesPerFeed).toList();
}

String _child(XmlElement item, String name) {
  for (final child in item.childElements) {
    if (child.name.qualified == name) return child.innerText;
  }
  return '';
}

Uri? _image(XmlElement item) {
  for (final child in item.childElements) {
    final name = child.name.qualified;
    if (name != 'media:thumbnail' &&
        name != 'media:content' &&
        name != 'enclosure') {
      continue;
    }
    final type = child.getAttribute('type') ?? child.getAttribute('medium');
    if (type != null && !type.contains('image')) continue;
    final uri = Uri.tryParse(child.getAttribute('url') ?? '');
    if (uri != null && uri.scheme == 'https') return uri;
  }
  return null;
}

String _short(String text) {
  if (text.length <= 220) return text;
  final space = text.substring(0, 220).lastIndexOf(' ');
  return '${text.substring(0, space > 120 ? space : 220)}…';
}

/// Plain text of [value], which may hold HTML and entities.
String _clean(String value) {
  final text = value.contains('<') || value.contains('&')
      ? (html.parseFragment(value).text ?? '')
      : value;
  return text.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Paragraphs of a snippet that may be plain text or HTML.
List<String> _paragraphsOf(String value) {
  if (value.trim().isEmpty) return const [];
  if (!value.contains('<')) {
    final text = _clean(value);
    return text.isEmpty ? const [] : [text];
  }
  final paragraphs = _collect(
    html.parseFragment(value).querySelectorAll('p'),
    minLength: 20,
  );
  if (paragraphs.isNotEmpty) return paragraphs;
  final text = _clean(value);
  return text.length < 20 || _boilerplate.hasMatch(text) ? const [] : [text];
}

List<String> _collect(Iterable<dom.Element> elements, {int? minLength}) {
  final seen = <String>{};
  final result = <String>[];
  for (final element in elements) {
    final text = element.text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.length < (minLength ?? _minParagraph)) continue;
    if (_boilerplate.hasMatch(text)) continue;
    if (!seen.add(text)) continue;
    result.add(text);
    if (result.length == _maxParagraphs) break;
  }
  return result;
}

/// The story text of an article page: the paragraphs inside its `article`
/// (or `main`) element, without menus, adverts and notices. Empty when the
/// page has none.
List<String> parseArticlePage(String page) {
  final document = html.parse(page);
  for (final selector in [
    'article',
    '[itemprop=articleBody]',
    'main',
    'body',
  ]) {
    final scope = document.querySelector(selector);
    if (scope == null) continue;
    final paragraphs = _collect(scope.querySelectorAll('p'));
    if (paragraphs.join(' ').length >= 400) return paragraphs;
  }
  return const [];
}

const Map<String, int> _months = {
  'jan': 1,
  'feb': 2,
  'mar': 3,
  'apr': 4,
  'may': 5,
  'jun': 6,
  'jul': 7,
  'aug': 8,
  'sep': 9,
  'oct': 10,
  'nov': 11,
  'dec': 12,
};

final RegExp _date = RegExp(
  r'(\d{1,2})\s+([A-Za-z]{3})[a-z]*\s+(\d{2,4})\s+(\d{1,2}):(\d{2})'
  r'(?::(\d{2}))?\s*(GMT|UTC|UT|Z|[+-]\d{4})?',
);

/// An RFC 822 date as feeds write it, including two-digit years. Null if it
/// cannot be read.
DateTime? parseNewsDate(String text) {
  final match = _date.firstMatch(text);
  if (match == null) return null;
  final month = _months[match[2]!.toLowerCase()];
  if (month == null) return null;
  var year = int.parse(match[3]!);
  if (year < 100) year += 2000;
  final clock = DateTime.utc(
    year,
    month,
    int.parse(match[1]!),
    int.parse(match[4]!),
    int.parse(match[5]!),
    int.tryParse(match[6] ?? '') ?? 0,
  );
  final zone = match[7];
  if (zone == null || !RegExp(r'^[+-]\d{4}$').hasMatch(zone)) return clock;
  final offset = Duration(
    hours: int.parse(zone.substring(1, 3)),
    minutes: int.parse(zone.substring(3, 5)),
  );
  return zone.startsWith('-') ? clock.add(offset) : clock.subtract(offset);
}

/// The sentence of [paragraph] that holds [word], or null.
String? sentenceWith(String paragraph, String word) {
  final sentences = paragraph.split(RegExp(r'(?<=[.!?])["”’]?\s+'));
  final pattern = RegExp(
    '(?<![A-Za-z])${RegExp.escape(word)}(?![A-Za-z])',
    caseSensitive: false,
  );
  for (final sentence in sentences) {
    if (pattern.hasMatch(sentence)) return sentence.trim();
  }
  return null;
}
