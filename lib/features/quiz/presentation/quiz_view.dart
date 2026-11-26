import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/quiz/domain/answer_checker.dart';
import 'package:fluentpath/features/quiz/domain/quiz_session.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Runs one [QuizSession]. Give it a new key to start over.
class QuizView extends StatefulWidget {
  const QuizView({
    required this.exercises,
    required this.onFinished,
    this.onAnswered,
    this.showFeedback = true,
    this.header,
    this.session,
    super.key,
  });

  final List<Exercise> exercises;
  final ValueChanged<QuizSession> onFinished;

  /// Awaited before the learner can continue, so answers are not lost.
  final Future<void> Function(AnsweredQuestion answer)? onAnswered;

  /// False for tests such as placement, where answers are not revealed.
  final bool showFeedback;
  final Widget? header;

  /// Lets tests control the order of choices.
  final QuizSession? session;

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  late final QuizSession _session =
      widget.session ?? QuizSession(widget.exercises);
  final TextEditingController _text = TextEditingController();
  String? _choice;
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  bool get _isChoice => _session.current.type == ExerciseType.multipleChoice;

  String get _draft => _isChoice ? _choice ?? '' : _text.text.trim();

  Future<void> _submit() async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).progressSaveError;
    final answer = _session.submit(_draft);
    setState(() => _saving = true);
    try {
      await widget.onAnswered?.call(answer);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (!widget.showFeedback) _next();
  }

  void _next() {
    setState(() {
      _session.advance();
      _choice = null;
      _text.clear();
    });
    if (_session.isFinished) widget.onFinished(_session);
  }

  @override
  Widget build(BuildContext context) {
    if (_session.isFinished) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final exercise = _session.current;
    final answer = _session.currentAnswer;
    final revealed = answer != null && widget.showFeedback;

    return AppPage(
      key: ValueKey(_session.index),
      children: [
        ?widget.header,
        AppProgressIndicator(
          value: _session.index / _session.length,
          semanticsLabel: l10n.quizProgress,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.questionOf(_session.index + 1, _session.length)),
        const SizedBox(height: AppSpacing.md),
        Text(exercise.prompt.en, style: theme.textTheme.titleLarge),
        if (context.explainsInBangla) Text(exercise.prompt.bn),
        const SizedBox(height: AppSpacing.md),
        if (_isChoice)
          RadioGroup<String>(
            groupValue: _choice,
            onChanged: (value) {
              if (answer == null) setState(() => _choice = value);
            },
            child: Column(
              children: [
                for (final choice in _session.currentChoices)
                  RadioListTile<String>(
                    value: choice,
                    enabled: answer == null,
                    title: Text(choice),
                  ),
              ],
            ),
          )
        else
          TextField(
            controller: _text,
            enabled: answer == null,
            autocorrect: false,
            enableSuggestions: false,
            maxLength: 200,
            decoration: InputDecoration(labelText: l10n.yourAnswer),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) {
              if (_draft.isNotEmpty && answer == null) _submit();
            },
          ),
        const SizedBox(height: AppSpacing.md),
        if (revealed) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      answer.isCorrect ? Icons.check_circle : Icons.cancel,
                      color: answer.isCorrect
                          ? theme.colorScheme.secondary
                          : theme.colorScheme.error,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        answer.isCorrect
                            ? l10n.answerCorrect
                            : l10n.answerIncorrect(
                                AnswerChecker.correctAnswer(exercise),
                              ),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(context.explain(exercise.explanation)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (revealed)
          AppButton(
            label: l10n.actionContinue,
            expand: true,
            isLoading: _saving,
            onPressed: _next,
          )
        else
          AppButton(
            label: l10n.actionCheck,
            expand: true,
            isLoading: _saving,
            onPressed: _draft.isEmpty || answer != null ? null : _submit,
          ),
      ],
    );
  }
}
