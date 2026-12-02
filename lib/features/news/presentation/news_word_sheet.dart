import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/news/data/sentence_translator.dart';
import 'package:fluentpath/features/online_lookup/domain/online_dictionary.dart';
import 'package:fluentpath/features/online_lookup/presentation/online_lookup_panel.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/data/study_providers.dart';
import 'package:fluentpath/features/reading/domain/word_lookup.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The most other forms of a word searched online, for example "government"
/// for "governments".
const int _maxOtherForms = 3;

/// The Bangla meaning of [tapped], sentences that show how to use it, and the
/// sentence it came from, in a small panel under the text so that the article
/// stays visible and other words can still be tapped. [entry] is the app's
/// own vocabulary entry, when it has one.
class NewsWordPanel extends StatelessWidget {
  const NewsWordPanel({
    required this.tapped,
    required this.entry,
    required this.sentence,
    required this.onClose,
    super.key,
  });

  final String tapped;
  final VocabularyEntry? entry;
  final String? sentence;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Material(
      elevation: 8,
      color: theme.colorScheme.surface,
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.42,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(tapped, style: theme.textTheme.titleLarge),
                    ),
                    SpeakButton(tapped),
                    IconButton(
                      tooltip: l10n.actionClose,
                      icon: const Icon(Icons.close),
                      onPressed: onClose,
                    ),
                  ],
                ),
              ),
              Flexible(
                child: _NewsWordSheet(
                  tapped: tapped,
                  entry: entry,
                  sentence: sentence,
                  onClose: onClose,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NewsWordSheet extends ConsumerStatefulWidget {
  const _NewsWordSheet({
    required this.tapped,
    required this.entry,
    required this.sentence,
    required this.onClose,
  });

  final String tapped;
  final VocabularyEntry? entry;
  final String? sentence;
  final VoidCallback onClose;

  @override
  ConsumerState<_NewsWordSheet> createState() => _NewsWordSheetState();
}

class _NewsWordSheetState extends ConsumerState<_NewsWordSheet> {
  /// A word the app has is shown first, and the internet only on request.
  late bool _online = widget.entry == null;
  bool _translating = false;
  SentenceResult? _translation;

  Future<void> _translate() async {
    final sentence = widget.sentence;
    if (sentence == null) return;
    setState(() {
      _translating = true;
      _translation = null;
    });
    final result = await ref
        .read(sentenceTranslatorProvider)
        .toBangla(sentence);
    if (mounted) {
      setState(() {
        _translating = false;
        _translation = result;
      });
    }
  }

  Future<void> _addToReview(VocabularyEntry word) async {
    final profile = await ref.read(currentProfileProvider.future);
    await ref.read(studyVocabularyRepositoryProvider).addToReview(profile.id, [
      word.id,
    ]);
    ref.read(learnerDataRevisionProvider.notifier).bump();
    if (mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final entry = widget.entry;
    final term = searchableTerm(widget.tapped);
    final others = <String>[
      for (final form in baseForms(widget.tapped))
        if (searchableTerm(form) case final other? when other != term) other,
    ].take(_maxOtherForms).toList();
    final sentence = widget.sentence;
    final translation = _translation;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (entry != null) ...[
            VocabularyCard(entry: entry),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.addToReview,
              icon: Icons.add,
              onPressed: () => _addToReview(entry),
            ),
          ],
          if (term != null) ...[
            const SizedBox(height: AppSpacing.sm),
            if (_online)
              OnlineLookupPanel(term: term, alternatives: others)
            else
              AppButton(
                label: l10n.moreOnline,
                icon: Icons.travel_explore,
                variant: AppButtonVariant.secondary,
                onPressed: () => setState(() => _online = true),
              ),
          ],
          if (sentence != null) ...[
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.sentenceInArticle,
                    style: theme.textTheme.labelLarge,
                  ),
                  Row(
                    children: [
                      Expanded(child: Text(sentence)),
                      SpeakButton(sentence),
                    ],
                  ),
                  if (translation is SentenceTranslated) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      translation.bangla,
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      l10n.sentenceTranslationNote,
                      style: theme.textTheme.bodySmall,
                    ),
                  ] else if (_translating)
                    const Padding(
                      padding: EdgeInsets.only(top: AppSpacing.sm),
                      child: LinearProgressIndicator(),
                    )
                  else ...[
                    if (translation is SentenceOffline)
                      Text(l10n.newsOffline)
                    else if (translation is SentenceUnavailable)
                      Text(l10n.sentenceTranslationFailed),
                    AppButton(
                      label: l10n.translateSentence,
                      icon: Icons.translate,
                      variant: AppButtonVariant.text,
                      onPressed: _translate,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
