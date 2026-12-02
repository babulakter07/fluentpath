import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/data/study_providers.dart';
import 'package:fluentpath/features/progress/presentation/study_tracker.dart';
import 'package:fluentpath/features/vocabulary/domain/review_scheduler.dart';
import 'package:fluentpath/features/vocabulary/domain/study_vocabulary_repository.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class FlashcardsScreen extends ConsumerStatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  ConsumerState<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends ConsumerState<FlashcardsScreen> {
  late final StudyTracker _tracker;
  List<StudyWord>? _cards;
  bool _failed = false;
  bool _revealed = false;
  bool _saving = false;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _tracker = StudyTracker(ref, 'vocabulary');
    _load();
  }

  @override
  void dispose() {
    _tracker.close();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final profile = await ref.read(currentProfileProvider.future);
      final cards = await ref
          .read(studyVocabularyRepositoryProvider)
          .dueCards(profile.id);
      if (mounted) setState(() => _cards = cards);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _rate(ReviewRating rating) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).progressSaveError;
    setState(() => _saving = true);
    try {
      final profile = await ref.read(currentProfileProvider.future);
      await ref
          .read(studyVocabularyRepositoryProvider)
          .rate(profile.id, _cards![_index].entry.id, rating);
      _tracker.didSomething(profile.id);
      ref.read(learnerDataRevisionProvider.notifier).bump();
      if (mounted) {
        setState(() {
          _index++;
          _revealed = false;
        });
        if (_index >= _cards!.length) await _tracker.finish();
      }
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.flashcardsTitle)),
      body: _body(l10n),
    );
  }

  Widget _body(AppLocalizations l10n) {
    if (_failed) {
      return AppErrorState(
        title: l10n.loadErrorTitle,
        message: l10n.loadErrorMessage,
        actionLabel: l10n.actionRetry,
        onAction: () {
          setState(() => _failed = false);
          _load();
        },
      );
    }
    final cards = _cards;
    if (cards == null) return const Center(child: CircularProgressIndicator());
    if (_index >= cards.length) {
      return AppEmptyState(
        icon: Icons.style_outlined,
        title: cards.isEmpty ? l10n.noCardsTitle : l10n.sessionDone,
        message: cards.isEmpty ? l10n.noCardsMessage : l10n.quizDone,
      );
    }
    final theme = Theme.of(context);
    final entry = cards[_index].entry;
    return AppPage(
      children: [
        Text(l10n.questionOf(_index + 1, cards.length)),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Text(entry.word, style: theme.textTheme.headlineMedium),
              Text('/${entry.ipa}/ · ${entry.partOfSpeech}'),
              SpeakButton(entry.word),
              if (_revealed) ...[
                const Divider(),
                Text(entry.meaningBn, style: theme.textTheme.titleLarge),
                Text(entry.definitionEn, textAlign: TextAlign.center),
                for (final example in entry.examples)
                  EnglishSentence(en: example.en, bn: example.bn),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (!_revealed) ...[
          Text(l10n.recallHint, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.showAnswer,
            expand: true,
            onPressed: () => setState(() => _revealed = true),
          ),
        ] else
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final (rating, label) in [
                (ReviewRating.again, l10n.rateAgain),
                (ReviewRating.hard, l10n.rateHard),
                (ReviewRating.good, l10n.rateGood),
                (ReviewRating.easy, l10n.rateEasy),
              ])
                AppButton(
                  label: label,
                  variant: rating == ReviewRating.good
                      ? AppButtonVariant.primary
                      : AppButtonVariant.secondary,
                  onPressed: _saving ? null : () => _rate(rating),
                ),
            ],
          ),
      ],
    );
  }
}
