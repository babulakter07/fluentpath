import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/news/data/news_providers.dart';
import 'package:fluentpath/features/news/data/news_repository.dart';
import 'package:fluentpath/features/news/domain/news_models.dart';
import 'package:fluentpath/features/news/presentation/news_article_screen.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Popular Bangladeshi and international news sites, read as English practice.
class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.newsTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.newsBangladesh),
              Tab(text: l10n.newsInternational),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _RegionTab(NewsRegion.bangladesh),
            _RegionTab(NewsRegion.international),
          ],
        ),
      ),
    );
  }
}

class _RegionTab extends ConsumerStatefulWidget {
  const _RegionTab(this.region);

  final NewsRegion region;

  @override
  ConsumerState<_RegionTab> createState() => _RegionTabState();
}

class _RegionTabState extends ConsumerState<_RegionTab>
    with AutomaticKeepAliveClientMixin {
  late final List<NewsSource> _sources = [
    for (final source in newsSources)
      if (source.region == widget.region) source,
  ];
  late NewsSource _selected = _sources.first;

  @override
  bool get wantKeepAlive => true;

  Future<void> _refresh() async {
    final source = _selected;
    try {
      await ref.read(newsRepositoryProvider).articles(source, refresh: true);
    } on NewsFailure {
      // The list below shows the failure.
    }
    ref.invalidate(newsFeedProvider(source.id));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final articles = ref.watch(newsFeedProvider(_selected.id));
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            0,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final source in _sources)
                  ChoiceChip(
                    label: Text(source.name),
                    selected: source == _selected,
                    onSelected: (_) => setState(() => _selected = source),
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: articles.when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => AppErrorState(
              title: l10n.loadErrorTitle,
              message: error is NewsFailure && error.offline
                  ? l10n.newsOffline
                  : l10n.newsLoadFailed(_selected.name),
              actionLabel: l10n.actionRetry,
              onAction: _refresh,
            ),
            data: (list) => RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  Text(l10n.newsIntro),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.newsNotice,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (final article in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _ArticleTile(article),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ArticleTile extends StatelessWidget {
  const _ArticleTile(this.article);

  final NewsArticle article;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final published = article.published;
    final image = article.imageUrl;
    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => NewsArticleScreen(article: article),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      style: theme.textTheme.titleMedium,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (article.summary != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        article.summary!,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      [
                        article.source.name,
                        if (published != null)
                          DateFormat('d MMM, h:mm a')
                              .format(published.toLocal()),
                      ].join(' · '),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (image != null) ...[
                const SizedBox(width: AppSpacing.sm),
                ExcludeSemantics(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Image.network(
                      image.toString(),
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
