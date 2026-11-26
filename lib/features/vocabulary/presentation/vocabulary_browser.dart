import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/content/data/content_providers.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/data/study_providers.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:fluentpath/features/vocabulary/domain/study_vocabulary_repository.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

typedef _Query = ({String text, String? level, bool notebook, int limit});

final _wordsProvider = FutureProvider.autoDispose
    .family<List<VocabularyEntry>, _Query>((ref, query) async {
      if (query.notebook) {
        ref.watch(learnerDataRevisionProvider);
        final profile = await ref.watch(currentProfileProvider.future);
        final words = await ref
            .watch(studyVocabularyRepositoryProvider)
            .notebook(profile.id);
        return [for (final word in words) word.entry];
      }
      return ref
          .watch(contentRepositoryProvider)
          .searchVocabulary(
            query: query.text,
            levelCode: query.level,
            limit: query.limit,
          );
    });

/// Search, level filter and the personal notebook.
class VocabularyBrowser extends ConsumerStatefulWidget {
  const VocabularyBrowser({super.key});

  @override
  ConsumerState<VocabularyBrowser> createState() => _VocabularyBrowserState();
}

class _VocabularyBrowserState extends ConsumerState<VocabularyBrowser> {
  static const int _pageSize = 30;

  String _text = '';
  String? _level;
  bool _notebook = false;
  int _limit = _pageSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = (
      text: _text,
      level: _level,
      notebook: _notebook,
      limit: _limit,
    );
    final words = ref.watch(_wordsProvider(query));
    final list = words.value ?? const <VocabularyEntry>[];

    return AppPage(
      children: [
        if (!_notebook)
          TextField(
            decoration: InputDecoration(
              labelText: l10n.searchWords,
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (value) => setState(() {
              _text = value;
              _limit = _pageSize;
            }),
          ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            FilterChip(
              label: Text(l10n.notebook),
              selected: _notebook,
              onSelected: (value) => setState(() => _notebook = value),
            ),
            if (!_notebook)
              for (final level in LevelProgression.levels)
                ChoiceChip(
                  label: Text(level),
                  selected: _level == level,
                  onSelected: (selected) =>
                      setState(() => _level = selected ? level : null),
                ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (words.hasError)
          AppButton(
            label: l10n.actionRetry,
            onPressed: () => ref.invalidate(_wordsProvider(query)),
          )
        else if (words.isLoading && list.isEmpty)
          const Center(child: CircularProgressIndicator())
        else if (list.isEmpty)
          Text(_notebook ? l10n.notebookEmpty : l10n.noWordsFound),
        for (final entry in list)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: VocabularyCard(
              entry: entry,
              onTap: () => showWordSheet(context, entry),
            ),
          ),
        if (!_notebook && list.length == _limit && _limit < 100)
          AppButton(
            label: l10n.loadMore,
            variant: AppButtonVariant.text,
            onPressed: () => setState(() => _limit += _pageSize),
          ),
      ],
    );
  }
}

Future<void> showWordSheet(BuildContext context, VocabularyEntry entry) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: _WordDetails(entry: entry),
    ),
  );
}

class _WordDetails extends ConsumerStatefulWidget {
  const _WordDetails({required this.entry});

  final VocabularyEntry entry;

  @override
  ConsumerState<_WordDetails> createState() => _WordDetailsState();
}

class _WordDetailsState extends ConsumerState<_WordDetails> {
  final TextEditingController _note = TextEditingController();
  WordStatus? _status;

  @override
  void initState() {
    super.initState();
    _refresh(setNote: true);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _refresh({bool setNote = false}) async {
    final profile = await ref.read(currentProfileProvider.future);
    final status = await ref
        .read(studyVocabularyRepositoryProvider)
        .status(profile.id, widget.entry.id);
    if (!mounted) return;
    setState(() {
      _status = status;
      if (setNote) _note.text = status.note ?? '';
    });
  }

  Future<void> _change(
    Future<void> Function(StudyVocabularyRepository words, int profileId)
    action,
  ) async {
    final profile = await ref.read(currentProfileProvider.future);
    await action(ref.read(studyVocabularyRepositoryProvider), profile.id);
    ref.read(learnerDataRevisionProvider.notifier).bump();
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final entry = widget.entry;
    final status = _status;
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(entry.word, style: theme.textTheme.headlineMedium),
            ),
            SpeakButton(entry.word),
            IconButton(
              tooltip: l10n.favorite,
              icon: Icon(
                status?.isFavorite ?? false ? Icons.star : Icons.star_border,
              ),
              onPressed: status == null
                  ? null
                  : () => _change(
                      (words, id) =>
                          words.setFavorite(id, entry.id, !status.isFavorite),
                    ),
            ),
          ],
        ),
        Text('/${entry.ipa}/ · ${entry.partOfSpeech}'),
        Text(entry.meaningBn, style: theme.textTheme.titleMedium),
        Text(entry.definitionEn),
        if (entry.synonyms.isNotEmpty)
          Text(l10n.synonyms(entry.synonyms.join(', '))),
        if (entry.antonyms.isNotEmpty)
          Text(l10n.antonyms(entry.antonyms.join(', '))),
        for (final example in entry.examples)
          EnglishSentence(en: example.en, bn: example.bn),
        const SizedBox(height: AppSpacing.sm),
        if (status?.card != null)
          Text(status!.card!.isMastered ? l10n.wordMastered : l10n.wordInReview)
        else
          AppButton(
            label: l10n.addToReview,
            variant: AppButtonVariant.secondary,
            onPressed: status == null
                ? null
                : () =>
                      _change((words, id) => words.addToReview(id, [entry.id])),
          ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: l10n.myNote,
          controller: _note,
          maxLength: StudyVocabularyRepository.maxNoteLength,
          maxLines: 3,
        ),
        AppButton(
          label: l10n.saveNote,
          onPressed: status == null
              ? null
              : () async {
                  await _change(
                    (words, id) => words.saveNote(id, entry.id, _note.text),
                  );
                  if (context.mounted) Navigator.of(context).pop();
                },
        ),
      ],
    );
  }
}
