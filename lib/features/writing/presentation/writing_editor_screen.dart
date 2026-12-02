import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/presentation/study_tracker.dart';
import 'package:fluentpath/features/writing/data/writing_providers.dart';
import 'package:fluentpath/features/writing/domain/writing_checker.dart';
import 'package:fluentpath/features/writing/domain/writing_prompt.dart';
import 'package:fluentpath/features/writing/domain/writing_repository.dart';
import 'package:fluentpath/features/writing/presentation/writing_issue_list.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Write, check, improve and save. Without a prompt the learner picks the kind.
class WritingEditorScreen extends ConsumerStatefulWidget {
  const WritingEditorScreen({this.prompt, super.key});

  final WritingPrompt? prompt;

  @override
  ConsumerState<WritingEditorScreen> createState() => _WritingEditorState();
}

class _WritingEditorState extends ConsumerState<WritingEditorScreen> {
  late final StudyTracker _tracker;
  final TextEditingController _text = TextEditingController();
  late WritingKind _kind = widget.prompt?.kind ?? WritingKind.paragraph;
  List<WritingIssue>? _issues;
  final Set<int> _ticked = {};
  String? _savedText;
  int? _savedId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _tracker = StudyTracker(ref, 'writing');
  }

  @override
  void dispose() {
    _tracker.close();
    _text.dispose();
    super.dispose();
  }

  void _check() {
    FocusScope.of(context).unfocus();
    setState(
      () => _issues = ref.read(writingCorrectorProvider).check(_text.text),
    );
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final corrector = ref.read(writingCorrectorProvider);
    final repository = ref.read(writingRepositoryProvider);
    final body = _text.text;
    setState(() => _saving = true);
    try {
      final profile = await ref.read(currentProfileProvider.future);
      final issues = corrector.check(body.trimRight());
      _savedId = await repository.save(
        profile.id,
        replacing: _savedId,
        kind: _kind,
        body: body,
        issues: issues,
        source: corrector.source,
      );
      _tracker.didSomething(profile.id);
      await _tracker.finish();
      if (mounted) setState(() => _savedText = body);
      messenger.showSnackBar(SnackBar(content: Text(l10n.writingSaved)));
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      messenger.showSnackBar(SnackBar(content: Text(l10n.progressSaveError)));
    }
    if (mounted) setState(() => _saving = false);
  }

  bool get _hasUnsavedWriting =>
      _text.text.trim().isNotEmpty && _text.text != _savedText;

  Future<void> _confirmLeave() async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final leave = await showAppConfirmDialog(
      context,
      title: l10n.discardWritingTitle,
      message: l10n.discardWritingMessage,
      confirmLabel: l10n.discardWritingAction,
      cancelLabel: l10n.keepWritingAction,
      isDestructive: true,
    );
    // pop, unlike maybePop, is not blocked by this screen's PopScope.
    if (leave && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasUnsavedWriting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: _editor(context),
    );
  }

  Widget _editor(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final prompt = widget.prompt;
    final words = wordCount(_text.text);
    final issues = _issues;
    final empty = _text.text.trim().isEmpty;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          prompt == null ? l10n.freeWriting : context.explain(prompt.title),
        ),
      ),
      body: AppPage(
        children: [
          if (prompt != null)
            Text(context.explain(prompt.task), style: theme.textTheme.bodyLarge)
          else
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final kind in WritingKind.values)
                  ChoiceChip(
                    label: Text(writingKindLabelFor(l10n, kind)),
                    selected: _kind == kind,
                    onSelected: (_) => setState(() => _kind = kind),
                  ),
              ],
            ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _text,
            minLines: 6,
            maxLines: 16,
            inputFormatters: [
              CodePointLimitFormatter(WritingRepository.maxLength),
            ],
            buildCounter: codePointCounter(_text, WritingRepository.maxLength),
            textCapitalization: TextCapitalization.sentences,
            // Phone suggestions would hide the learner's own mistakes.
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: l10n.yourWriting,
              alignLabelWithHint: true,
            ),
            onChanged: (_) => setState(() => _issues = null),
          ),
          Text(
            prompt == null
                ? l10n.wordsWritten(words)
                : l10n.wordsOfMinimum(words, prompt.minimumWords),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.checkWriting,
            icon: Icons.spellcheck,
            variant: AppButtonVariant.secondary,
            expand: true,
            onPressed: empty ? null : _check,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.actionSave,
            icon: Icons.save_outlined,
            expand: true,
            isLoading: _saving,
            onPressed: empty || _savedText == _text.text ? null : _save,
          ),
          if (issues != null) ...[
            const SizedBox(height: AppSpacing.md),
            WritingIssueList(
              text: _text.text,
              issues: issues,
              onApplyAll: () {
                final corrected = RuleBasedWritingChecker.apply(
                  _text.text,
                  issues,
                );
                _text.text = String.fromCharCodes(
                  corrected.runes.take(WritingRepository.maxLength),
                );
                _check();
              },
            ),
          ],
          if (prompt != null) ...[
            AppSectionTitle(l10n.selfCheck),
            for (final (index, line) in prompt.checklist.indexed)
              CheckboxListTile(
                value: _ticked.contains(index),
                title: Text(context.explain(line)),
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (value) => setState(
                  () => value == true
                      ? _ticked.add(index)
                      : _ticked.remove(index),
                ),
              ),
            // Shown only after an attempt, so it is not simply copied.
            if (words >= prompt.minimumWords)
              ExpansionTile(
                title: Text(l10n.modelAnswer),
                childrenPadding: const EdgeInsets.all(AppSpacing.md),
                children: [SelectableText(prompt.modelAnswer)],
              )
            else
              Text(l10n.modelAnswerLocked(prompt.minimumWords)),
          ],
        ],
      ),
    );
  }
}
