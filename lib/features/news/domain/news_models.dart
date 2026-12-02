/// Online news used as reading practice.
library;

enum NewsRegion { bangladesh, international }

class NewsSource {
  const NewsSource({
    required this.id,
    required this.name,
    required this.region,
    required this.feed,
    required this.site,
  });

  final String id;
  final String name;
  final NewsRegion region;

  /// Public RSS feed of the publisher.
  final Uri feed;

  /// Publisher's home page, so the learner knows where the text comes from.
  final Uri site;
}

/// English-language editions, because the app teaches English. Every address
/// is a public RSS feed that the publisher offers to readers and apps.
final List<NewsSource> newsSources = [
  NewsSource(
    id: 'daily-star',
    name: 'The Daily Star',
    region: NewsRegion.bangladesh,
    feed: Uri.https('www.thedailystar.net', '/news/rss.xml'),
    site: Uri.https('www.thedailystar.net', '/'),
  ),
  NewsSource(
    id: 'prothom-alo',
    name: 'Prothom Alo English',
    region: NewsRegion.bangladesh,
    feed: Uri.https('en.prothomalo.com', '/feed'),
    site: Uri.https('en.prothomalo.com', '/'),
  ),
  NewsSource(
    id: 'tbs',
    name: 'The Business Standard',
    region: NewsRegion.bangladesh,
    feed: Uri.https('www.tbsnews.net', '/bangladesh/rss.xml'),
    site: Uri.https('www.tbsnews.net', '/'),
  ),
  NewsSource(
    id: 'bbc',
    name: 'BBC News',
    region: NewsRegion.international,
    feed: Uri.https('feeds.bbci.co.uk', '/news/world/rss.xml'),
    site: Uri.https('www.bbc.com', '/news'),
  ),
  NewsSource(
    id: 'al-jazeera',
    name: 'Al Jazeera',
    region: NewsRegion.international,
    feed: Uri.https('www.aljazeera.com', '/xml/rss/all.xml'),
    site: Uri.https('www.aljazeera.com', '/'),
  ),
  NewsSource(
    id: 'guardian',
    name: 'The Guardian',
    region: NewsRegion.international,
    feed: Uri.https('www.theguardian.com', '/world/rss'),
    site: Uri.https('www.theguardian.com', '/world'),
  ),
  NewsSource(
    id: 'npr',
    name: 'NPR News',
    region: NewsRegion.international,
    feed: Uri.https('feeds.npr.org', '/1001/rss.xml'),
    site: Uri.https('www.npr.org', '/'),
  ),
];

class NewsArticle {
  const NewsArticle({
    required this.source,
    required this.title,
    required this.link,
    this.summary,
    this.published,
    this.imageUrl,
    this.feedParagraphs = const [],
  });

  final NewsSource source;
  final String title;
  final Uri link;

  /// One or two sentences from the feed, for the list.
  final String? summary;
  final DateTime? published;
  final Uri? imageUrl;

  /// Text that came inside the feed. Used when the article page cannot be read.
  final List<String> feedParagraphs;
}

/// The readable text of an article.
class NewsText {
  const NewsText({required this.paragraphs, required this.complete});

  final List<String> paragraphs;

  /// False when only the short text from the feed could be shown.
  final bool complete;
}
