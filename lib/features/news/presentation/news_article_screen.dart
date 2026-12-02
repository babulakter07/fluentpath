import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/speech/speech_output.dart';
import 'package:fluentpath/features/content/data/content_providers.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/news/data/news_providers.dart';
import 'package:fluentpath/features/news/data/news_repository.dart';
import 'package:fluentpath/features/news/domain/news_models.dart';
import 'package:fluentpath/features/news/domain/news_parsing.dart';
import 'package:fluentpath/features/news/presentation/news_word_sheet.dart';
import 'package:fluentpath/features/online_lookup/data/online_lookup_providers.dart';
import 'package:fluentpath/features/reading/domain/word_lookup.dart';
import 'package:fluentpath/features/reading/presentation/passage_screen.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// One news article. Every English word can be tapped for its Bangla meaning
/// and for sentences that show how to use it.
class NewsArticleScreen extends ConsumerStatefulWidget {
  const NewsArticleScreen({required this.article, super.key});

  final NewsArticle article;

  @override
  ConsumerState<NewsArticleScreen> createState() => _NewsArticleScreenState();
}

class _NewsArticleScreenState extends ConsumerState<NewsArticleScreen> {
  late final SpeechOutput _speech;

  /// The word whose meaning is shown under the text.
  ({String word, VocabularyEntry? entry, String? sentence})? _selected;

  @override
  void initState() {
    super.initState();
    _speech = ref.read(speechOutputProvider);
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }

  Future<void> _openOriginal() async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).linkFailed;
    if (!await ref.read(linkOpenerProvider)(widget.article.link)) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  Future<void> _lookUp(String tapped, String paragraph) async {
    final content = ref.read(contentRepositoryProvider);
    VocabularyEntry? entry;
    for (final form in baseForms(tapped)) {
      final found = await content.searchVocabulary(query: form, limit: 10);
      entry = found.where((e) => e.word.toLowerCase() == form).firstOrNull;
      if (entry != null) break;
    }
    if (!mounted) return;
    setState(
      () => _selected = (
        word: tapped,
        entry: entry,
        sentence: sentenceWith(paragraph, tapped),
      ),
    );
  }

  /// The whole story, or only the title when it is too long to read aloud.
  String _spoken(NewsArticle article, NewsText body) {
    final all = [article.title, ...body.paragraphs].join('\n');
    return all.length > 3000 ? article.title : all;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final article = widget.article;
    final text = ref.watch(newsTextProvider(article));
    return Scaffold(
      appBar: AppBar(
        title: Text(article.source.name),
        actions: [
          IconButton(
            tooltip: l10n.newsOpenOriginal,
            icon: const Icon(Icons.open_in_new),
            onPressed: _openOriginal,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: _story(l10n, theme, article, text)),
          if (_selected case final selected?)
            NewsWordPanel(
              key: ValueKey('${selected.word}|${selected.sentence}'),
              tapped: selected.word,
              entry: selected.entry,
              sentence: selected.sentence,
              onClose: () => setState(() => _selected = null),
            ),
        ],
      ),
    );
  }

  Widget _story(
    AppLocalizations l10n,
    ThemeData theme,
    NewsArticle article,
    AsyncValue<NewsText> text,
  ) {
    return text.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => AppErrorState(
        title: l10n.loadErrorTitle,
        message: error is NewsFailure && error.offline
            ? l10n.newsOffline
            : l10n.newsLoadFailed(article.source.name),
        actionLabel: l10n.actionRetry,
        onAction: () => ref.invalidate(newsTextProvider(article)),
      ),
      data: (body) => AppPage(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.newsFrom(article.source.name),
                  style: theme.textTheme.bodySmall,
                ),
              ),
              SpeakButton(_spoken(article, body)),
            ],
          ),
          Text(l10n.newsTapHint, style: theme.textTheme.bodySmall),
          const SizedBox(height: AppSpacing.md),
          // The title can be tapped too.
          TappableText(
            article.title,
            onWord: (word) => _lookUp(word, article.title),
          ),
          for (final paragraph in body.paragraphs)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: TappableText(
                paragraph,
                onWord: (word) => _lookUp(word, paragraph),
              ),
            ),
          if (!body.complete) ...[
            const SizedBox(height: AppSpacing.md),
            Text(l10n.newsShortText),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: l10n.newsOpenOriginal,
            icon: Icons.open_in_new,
            variant: AppButtonVariant.secondary,
            expand: true,
            onPressed: _openOriginal,
          ),
        ],
      ),
    );
  }
}
