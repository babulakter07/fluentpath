import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/content/data/content_providers.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/online_lookup/domain/online_dictionary.dart';
import 'package:fluentpath/features/online_lookup/presentation/online_lookup_panel.dart';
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
      final content = ref.watch(contentRepositoryProvider);
      // One query returns a limited page, so longer lists are read in pages.
      final words = <VocabularyEntry>[];
      while (words.length < query.limit) {
        final page = await content.searchVocabulary(
          query: query.text,
          levelCode: query.level,
          limit: query.limit - words.length,
          offset: words.length,
        );
        if (page.isEmpty) break;
        words.addAll(page);
      }
      return words;
    });

/// Words matching a search at any level, to know whether the app has them.
final _anyLevelProvider = FutureProvider.autoDispose
    .family<List<VocabularyEntry>, String>(
      (ref, text) => ref
          .watch(contentRepositoryProvider)
          .searchVocabulary(query: text, limit: 20),
    );

/// A pause this long means the learner has finished typing.
const Duration _typingPause = Duration(milliseconds: 1500);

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

  /// A word to search online at once, because the learner asked.
  String? _askedOnline;

  /// Offers the internet when the app does not have the searched word: at once
  /// if nothing matches, or as a button if only longer words do.
  List<Widget> _online(AppLocalizations l10n) {
    final term = searchableTerm(_text);
    if (term == null) return const [];
    final matches = ref.watch(_anyLevelProvider(_text)).value;
    if (matches == null) return const [];
    final Widget child;
    if (_askedOnline == term) {
      if (matches.any((word) => word.word.toLowerCase() == term)) {
        return const [];
      }
      child = OnlineLookupPanel(term: term);
    } else if (matches.isEmpty) {
      child = OnlineLookupPanel(term: term, delay: _typingPause);
    } else if (_level != null &&
        (ref.watch(_wordsProvider(_currentQuery)).value?.isEmpty ?? false)) {
      return [Text(l10n.foundInOtherLevel)];
    } else if (!isBangla(term) &&
        !matches.any((word) => word.word.toLowerCase() == term)) {
      child = AppButton(
        label: l10n.searchOnline(term),
        icon: Icons.travel_explore,
        variant: AppButtonVariant.secondary,
        expand: true,
        onPressed: () => setState(() => _askedOnline = term),
      );
    } else {
      return const [];
    }
    return [child, const SizedBox(height: AppSpacing.sm)];
  }

  _Query get _currentQuery =>
      (text: _text, level: _level, notebook: _notebook, limit: _limit);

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
            textInputAction: TextInputAction.search,
            onSubmitted: (value) =>
                setState(() => _askedOnline = searchableTerm(value)),
            onChanged: (value) => setState(() {
              _text = value;
              _limit = _pageSize;
              _askedOnline = null;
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
        else if (list.isEmpty && (_notebook || searchableTerm(_text) == null))
          Text(_notebook ? l10n.notebookEmpty : l10n.noWordsFound),
        if (!_notebook && !words.isLoading && !words.hasError) ..._online(l10n),
        for (final entry in list)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: VocabularyCard(
              entry: entry,
              onTap: () => showWordSheet(context, entry),
            ),
          ),
        if (!_notebook && list.length == _limit)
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

  /// False if the change could not be saved.
  Future<bool> _change(
    Future<void> Function(StudyVocabularyRepository words, int profileId)
    action,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).progressSaveError;
    try {
      final profile = await ref.read(currentProfileProvider.future);
      await action(ref.read(studyVocabularyRepositoryProvider), profile.id);
      if (!mounted) return true;
      ref.read(learnerDataRevisionProvider.notifier).bump();
      await _refresh();
      return true;
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      messenger.showSnackBar(SnackBar(content: Text(failed)));
      return false;
    }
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
                  final saved = await _change(
                    (words, id) => words.saveNote(id, entry.id, _note.text),
                  );
                  if (saved && context.mounted) Navigator.of(context).pop();
                },
        ),
      ],
    );
  }
}
