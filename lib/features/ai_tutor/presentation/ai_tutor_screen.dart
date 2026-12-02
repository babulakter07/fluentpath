import 'dart:async';

import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/speech/speech_output.dart';
import 'package:fluentpath/features/ai_tutor/data/tutor_providers.dart';
import 'package:fluentpath/features/ai_tutor/domain/tutor_provider.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/online_lookup/presentation/online_lookup_panel.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class _Message {
  const _Message(this.text, {this.reply});

  final String text;

  /// Null for the learner's own messages.
  final TutorReply? reply;
}

/// A study helper built on the app's lessons and rules. It is labelled as such
/// so no answer is mistaken for a real AI model's.
class AiTutorScreen extends ConsumerStatefulWidget {
  const AiTutorScreen({
    required this.onOpenLesson,
    required this.onOpenConversation,
    required this.onOpenSpeaking,
    super.key,
  });

  final ValueChanged<String> onOpenLesson;
  final VoidCallback onOpenConversation;
  final VoidCallback onOpenSpeaking;

  @override
  ConsumerState<AiTutorScreen> createState() => _AiTutorScreenState();
}

class _AiTutorScreenState extends ConsumerState<AiTutorScreen> {
  static const int _maxMessages = 60;

  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final List<_Message> _messages = [];
  TutorTool _tool = TutorTool.correct;
  bool _busy = false;

  /// Counts cleared chats, so a late reply is not added to the new one.
  int _chat = 0;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String _toolLabel(AppLocalizations l10n, TutorTool tool) => switch (tool) {
    TutorTool.correct => l10n.toolCorrect,
    TutorTool.meaning => l10n.toolMeaning,
    TutorTool.grammar => l10n.skillGrammar,
    TutorTool.examples => l10n.toolExamples,
    TutorTool.quiz => l10n.toolQuiz,
  };

  String _hint(AppLocalizations l10n) => switch (_tool) {
    TutorTool.correct => l10n.hintCorrect,
    TutorTool.meaning => l10n.hintMeaning,
    TutorTool.grammar => l10n.hintGrammar,
    TutorTool.examples => l10n.hintExamples,
    TutorTool.quiz => l10n.hintQuiz,
  };

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final tool = _tool;
    final text = _input.text.trim();
    if (_busy || (text.isEmpty && tool != TutorTool.quiz)) return;
    final inBangla = context.explainsInBangla;
    final chat = _chat;
    setState(() {
      _busy = true;
      _messages.add(_Message(tool == TutorTool.quiz ? l10n.toolQuiz : text));
      _input.clear();
    });
    TutorReply reply;
    try {
      final profile = await ref.read(currentProfileProvider.future);
      reply = await ref
          .read(aiTutorProvider)
          .respond(
            TutorRequest(
              tool: tool,
              input: text,
              levelCode: profile.levelCode,
              inBangla: inBangla,
            ),
          );
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      reply = TutorReply(l10n.loadErrorMessage);
    }
    if (!mounted || chat != _chat) return;
    setState(() {
      _busy = false;
      _messages.add(_Message(reply.text, reply: reply));
      if (_messages.length > _maxMessages) {
        _messages.removeRange(0, _messages.length - _maxMessages);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  Future<void> _clearChat() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.clearChatTitle,
      message: l10n.clearChatMessage,
      confirmLabel: l10n.clearChatAction,
      cancelLabel: l10n.actionCancel,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    // A reply being read aloud belongs to the old chat.
    unawaited(ref.read(speechOutputProvider).stop());
    setState(() {
      _chat++;
      _busy = false;
      _messages.clear();
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navAiTutor),
        actions: [
          IconButton(
            tooltip: l10n.clearChat,
            icon: const Icon(Icons.refresh),
            onPressed: _messages.isEmpty ? null : _clearChat,
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.tutorBadge,
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(l10n.tutorExplanation),
                          Wrap(
                            children: [
                              AppButton(
                                label: l10n.conversationTitle,
                                icon: Icons.forum_outlined,
                                variant: AppButtonVariant.text,
                                onPressed: widget.onOpenConversation,
                              ),
                              AppButton(
                                label: l10n.speakingTitle,
                                icon: Icons.mic_none,
                                variant: AppButtonVariant.text,
                                onPressed: widget.onOpenSpeaking,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    for (final message in _messages) _bubble(l10n, message),
                  ],
                ),
              ),
              // With large text and the keyboard open there may not be room for
              // both rows, so they scroll, keeping the input field in view.
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: constraints.maxHeight),
                child: SingleChildScrollView(
                  reverse: true,
                  child: _composer(l10n),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _composer(AppLocalizations l10n) => Column(
    children: [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Row(
          children: [
            for (final tool in TutorTool.values)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: ChoiceChip(
                  label: Text(_toolLabel(l10n, tool)),
                  selected: _tool == tool,
                  onSelected: (_) => setState(() => _tool = tool),
                ),
              ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _input,
                enabled: _tool != TutorTool.quiz,
                minLines: 1,
                maxLines: 4,
                maxLength: 600,
                autocorrect: false,
                decoration: InputDecoration(
                  hintText: _hint(l10n),
                  counterText: '',
                ),
                onSubmitted: (_) => _send(),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.filled(
              tooltip: l10n.send,
              onPressed: _busy ? null : _send,
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _bubble(AppLocalizations l10n, _Message message) {
    final scheme = Theme.of(context).colorScheme;
    final reply = message.reply;
    final mine = reply == null;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(top: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        constraints: const BoxConstraints(maxWidth: 520),
        decoration: BoxDecoration(
          color: mine ? scheme.primaryContainer : scheme.surfaceContainerHigh,
          borderRadius: AppRadius.lgAll,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectableText(
              message.text,
              style: TextStyle(
                color: mine ? scheme.onPrimaryContainer : scheme.onSurface,
              ),
            ),
            if (reply?.speak != null) SpeakButton(reply!.speak!),
            if (reply?.onlineTerm != null)
              OnlineLookupPanel(term: reply!.onlineTerm!),
            if (reply?.lessonId != null)
              AppButton(
                label: l10n.openLesson,
                variant: AppButtonVariant.text,
                onPressed: () => widget.onOpenLesson(reply!.lessonId!),
              ),
          ],
        ),
      ),
    );
  }
}
