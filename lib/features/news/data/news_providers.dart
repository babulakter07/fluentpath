import 'package:fluentpath/features/news/data/news_repository.dart';
import 'package:fluentpath/features/news/domain/news_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final newsRepositoryProvider = Provider<NewsRepository>(
  (ref) => NewsRepository(),
);

/// Articles of one source, by [NewsSource.id].
final newsFeedProvider = FutureProvider.family<List<NewsArticle>, String>((
  ref,
  id,
) {
  final source = newsSources.firstWhere((source) => source.id == id);
  return ref.watch(newsRepositoryProvider).articles(source);
});

/// The text of one article, by its link.
final newsTextProvider = FutureProvider.family<NewsText, NewsArticle>(
  (ref, article) => ref.watch(newsRepositoryProvider).text(article),
);
