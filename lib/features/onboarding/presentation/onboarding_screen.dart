import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/onboarding/data/placement_providers.dart';
import 'package:fluentpath/features/onboarding/domain/placement_engine.dart';
import 'package:fluentpath/features/profile/data/profile_providers.dart';
import 'package:fluentpath/features/profile/domain/learner_profile.dart';
import 'package:fluentpath/features/profile/presentation/goal_fields.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:fluentpath/features/quiz/domain/quiz_session.dart';
import 'package:fluentpath/features/quiz/presentation/quiz_view.dart';
import 'package:fluentpath/features/settings/domain/app_settings.dart';
import 'package:fluentpath/features/settings/presentation/settings_controller.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

enum _Step { welcome, language, goals, time, name, level, test, result }

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({this.onRestoreBackup, super.key});

  final VoidCallback? onRestoreBackup;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  _Step _step = _Step.welcome;
  Set<LearningGoal> _goals = {};
  int _minutes = 15;
  final TextEditingController _name = TextEditingController();
  int _band = 0;
  String _level = 'A0';
  bool _creating = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _go(_Step step) => setState(() => _step = step);

  void _back() {
    // Leaving the test discards it.
    final previous = switch (_step) {
      _Step.test || _Step.result => _Step.level,
      _ => _Step.values[_step.index - 1],
    };
    _go(previous);
  }

  void _bandFinished(List<PlacementBand> bands, QuizSession session) {
    final band = bands[_band];
    if (PlacementEngine.passes(session.correctCount, session.length)) {
      if (_band + 1 < bands.length) {
        setState(() => _band++);
        return;
      }
      _level = PlacementEngine.topLevel;
    } else {
      _level = PlacementEngine.levelAfterFailure(
        band.levelCode,
        session.correctCount,
        session.length,
        isFirstBand: _band == 0,
      );
    }
    _go(_Step.result);
  }

  Future<void> _create() async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).progressSaveError;
    setState(() => _creating = true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .create(
            NewLearnerProfile(
              displayName: _name.text,
              levelCode: _level,
              dailyStudyMinutes: _minutes,
              goals: _goals,
            ),
          );
      // The router leaves onboarding once the profile is visible.
      ref.read(learnerDataRevisionProvider.notifier).bump();
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      messenger.showSnackBar(SnackBar(content: Text(failed)));
      if (mounted) setState(() => _creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: _step == _Step.welcome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('FluentPath'),
          leading: _step == _Step.welcome ? null : BackButton(onPressed: _back),
        ),
        body: _step == _Step.test
            ? _test(l10n)
            : AppPage(children: _page(l10n)),
      ),
    );
  }

  Widget _test(AppLocalizations l10n) {
    return AppAsyncView(
      value: ref.watch(placementBandsProvider),
      onRetry: () => ref.invalidate(placementBandsProvider),
      builder: (bands) => QuizView(
        key: ValueKey(_band),
        exercises: bands[_band].questions,
        showFeedback: false,
        header: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Text(l10n.placementHint),
        ),
        onFinished: (session) => _bandFinished(bands, session),
      ),
    );
  }

  List<Widget> _page(AppLocalizations l10n) {
    final theme = Theme.of(context);
    Widget title(String text) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Text(text, style: theme.textTheme.headlineMedium),
    );
    Widget next(_Step step, {bool enabled = true}) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: AppButton(
        label: l10n.actionContinue,
        expand: true,
        onPressed: enabled ? () => _go(step) : null,
      ),
    );

    switch (_step) {
      case _Step.welcome:
        return [
          title(l10n.homeWelcomeTitle),
          Text(l10n.tagline, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.onboardingIntro),
          next(_Step.language),
          if (widget.onRestoreBackup != null)
            AppButton(
              label: l10n.restoreFromBackup,
              variant: AppButtonVariant.text,
              expand: true,
              onPressed: widget.onRestoreBackup,
            ),
        ];
      case _Step.language:
        final settings = ref.watch(settingsControllerProvider);
        return [
          title(l10n.settingsExplanationLanguage),
          Text(l10n.settingsExplanationLanguageHint),
          RadioGroup<ExplanationLanguage>(
            groupValue: settings.explanationLanguage,
            onChanged: (value) {
              if (value == null) return;
              ref
                  .read(settingsControllerProvider.notifier)
                  .setExplanationLanguage(value);
            },
            child: Column(
              children: [
                for (final option in ExplanationLanguage.values)
                  RadioListTile<ExplanationLanguage>(
                    value: option,
                    title: Text(option.nativeName),
                  ),
              ],
            ),
          ),
          next(_Step.goals),
        ];
      case _Step.goals:
        return [
          title(l10n.onboardingGoals),
          GoalPicker(
            selected: _goals,
            onChanged: (goals) => setState(() => _goals = goals),
          ),
          next(_Step.time, enabled: _goals.isNotEmpty),
        ];
      case _Step.time:
        return [
          title(l10n.onboardingTime),
          DailyTimePicker(
            minutes: _minutes,
            onChanged: (value) => setState(() => _minutes = value),
          ),
          next(_Step.name),
        ];
      case _Step.name:
        return [
          title(l10n.onboardingName),
          AppTextField(
            label: l10n.yourName,
            controller: _name,
            maxLength: NewLearnerProfile.maxNameLength,
            onChanged: (_) => setState(() {}),
          ),
          next(_Step.level, enabled: _name.text.trim().isNotEmpty),
        ];
      case _Step.level:
        return [
          title(l10n.onboardingLevel),
          Text(l10n.placementIntro),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: l10n.placementStart,
            expand: true,
            onPressed: () => setState(() {
              _band = 0;
              _step = _Step.test;
            }),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.placementSkip,
            variant: AppButtonVariant.secondary,
            expand: true,
            onPressed: () {
              _level = LevelProgression.levels.first;
              _go(_Step.result);
            },
          ),
        ];
      case _Step.result:
        return [
          title(l10n.placementResult(_level)),
          Text(l10n.placementDisclaimer),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: l10n.startLearning,
            expand: true,
            isLoading: _creating,
            onPressed: _create,
          ),
        ];
      case _Step.test:
        return const [];
    }
  }
}
