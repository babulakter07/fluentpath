import 'dart:async';

import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/online_lookup/data/online_lookup_providers.dart';
import 'package:fluentpath/features/online_lookup/domain/online_dictionary.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Searches the internet for a word the app does not have, and shows the
/// result, or says that a connection is needed.
class OnlineLookupPanel extends ConsumerStatefulWidget {
  const OnlineLookupPanel({
    required this.term,
    this.alternatives = const [],
    this.delay = Duration.zero,
    super.key,
  });

  /// From [searchableTerm].
  final String term;

  /// Other forms of the word, tried in turn when [term] is not found, for
  /// example "run" for "running". Each must also come from [searchableTerm].
  final List<String> alternatives;

  /// Waited before searching, so that a word still being typed is not sent.
  final Duration delay;

  @override
  ConsumerState<OnlineLookupPanel> createState() => _OnlineLookupPanelState();
}

class _OnlineLookupPanelState extends ConsumerState<OnlineLookupPanel> {
  Timer? _timer;
  LookupOutcome? _outcome;

  /// Replies to an earlier word are ignored.
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(OnlineLookupPanel old) {
    super.didUpdateWidget(old);
    if (old.term != widget.term || old.delay != widget.delay) _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _schedule() {
    _timer?.cancel();
    _request++;
    _outcome = null;
    _timer = Timer(widget.delay, _search);
  }

  Future<void> _search() async {
    final request = ++_request;
    final dictionary = ref.read(onlineDictionaryProvider);
    // Other forms of the word are tried only until a dictionary entry is found.
    LookupOutcome best = const LookupNotFound();
    for (final term in [widget.term, ...widget.alternatives]) {
      final outcome = await dictionary.lookUp(term);
      if (!mounted || request != _request) return;
      if (outcome is LookupFound) {
        if (best is! LookupFound) best = outcome;
        if (outcome.word.meanings.isNotEmpty) {
          best = outcome;
          break;
        }
      } else if (outcome is! LookupNotFound) {
        if (best is LookupNotFound) best = outcome;
        break;
      }
    }
    setState(() => _outcome = best);
  }

  Future<void> _open(Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).linkFailed;
    if (!await ref.read(linkOpenerProvider)(uri)) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  Future<void> _openGemini() async {
    final messenger = ScaffoldMessenger.of(context);
    final copied = AppLocalizations.of(context).geminiCopied;
    await Clipboard.setData(ClipboardData(text: lookupQuestion(widget.term)));
    messenger.showSnackBar(SnackBar(content: Text(copied)));
    if (mounted) await _open(geminiUri);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final outcome = _outcome;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: switch (outcome) {
          null => [
            Text(l10n.searchingOnline(widget.term)),
            const SizedBox(height: AppSpacing.sm),
            LinearProgressIndicator(semanticsLabel: l10n.onlineResultTitle),
          ],
          LookupOffline() => [
            Row(
              children: [
                const ExcludeSemantics(child: Icon(Icons.wifi_off)),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(l10n.lookupOffline(widget.term))),
              ],
            ),
            _retry(l10n),
          ],
          LookupNotFound() => [
            Text(l10n.lookupNotFound(widget.term)),
            ..._links(l10n),
          ],
          LookupUnavailable() => [
            Text(l10n.lookupUnavailable),
            _retry(l10n),
            ..._links(l10n),
          ],
          LookupFound(:final word) => [..._word(l10n, theme, word)],
        },
      ),
    );
  }

  Widget _retry(AppLocalizations l10n) => AppButton(
    label: l10n.actionRetry,
    icon: Icons.refresh,
    variant: AppButtonVariant.text,
    onPressed: () => setState(() {
      _outcome = null;
      _search();
    }),
  );

  List<Widget> _word(
    AppLocalizations l10n,
    ThemeData theme,
    OnlineWord word,
  ) => [
    Text(l10n.onlineResultTitle, style: theme.textTheme.labelLarge),
    Row(
      children: [
        Expanded(child: Text(word.english, style: theme.textTheme.titleLarge)),
        SpeakButton(word.english),
      ],
    ),
    if (word.phonetic != null) Text(word.phonetic!),
    if (word.bangla != null)
      Text(word.bangla!, style: theme.textTheme.titleMedium),
    for (final meaning in word.meanings) ...[
      const SizedBox(height: AppSpacing.sm),
      Text(meaning.partOfSpeech, style: theme.textTheme.titleSmall),
      for (final definition in meaning.definitions) ...[
        Text('• ${definition.text}'),
        if (definition.example != null)
          Text('“${definition.example}”', style: theme.textTheme.bodySmall),
      ],
    ],
    if (word.examples.isNotEmpty) ...[
      const SizedBox(height: AppSpacing.sm),
      Text(l10n.usageTitle, style: theme.textTheme.titleSmall),
      for (final example in word.examples)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(example.english),
                    Text(example.bangla, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              SpeakButton(example.english),
            ],
          ),
        ),
      Text(l10n.usageSourceNote, style: theme.textTheme.bodySmall),
    ],
    if (word.partial) ...[
      Text(l10n.lookupPartial),
      _retry(l10n),
    ] else if (word.meanings.isEmpty)
      Text(l10n.lookupTranslationOnly),
    const SizedBox(height: AppSpacing.sm),
    Text(l10n.lookupSources, style: theme.textTheme.bodySmall),
    ..._links(l10n),
  ];

  List<Widget> _links(AppLocalizations l10n) => [
    const SizedBox(height: AppSpacing.sm),
    Text(l10n.searchMore),
    Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        AppButton(
          label: 'Google',
          icon: Icons.search,
          variant: AppButtonVariant.secondary,
          onPressed: () => _open(googleSearchUri(widget.term)),
        ),
        AppButton(
          label: 'ChatGPT',
          icon: Icons.open_in_new,
          variant: AppButtonVariant.secondary,
          onPressed: () => _open(chatGptUri(widget.term)),
        ),
        AppButton(
          label: 'Gemini',
          icon: Icons.content_copy,
          variant: AppButtonVariant.secondary,
          onPressed: _openGemini,
        ),
      ],
    ),
  ];
}
