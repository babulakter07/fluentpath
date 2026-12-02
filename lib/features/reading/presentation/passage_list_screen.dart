import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/reading/presentation/passage_catalog.dart';
import 'package:fluentpath/features/reading/presentation/passage_screen.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class PassageListScreen extends ConsumerWidget {
  const PassageListScreen({required this.mode, this.onDictation, super.key});

  final PassageMode mode;

  /// Sentence dictation, offered from the listening lab.
  final VoidCallback? onDictation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final listening = mode == PassageMode.listening;
    return Scaffold(
      appBar: AppBar(
        title: Text(listening ? l10n.listeningLabTitle : l10n.readingTitle),
      ),
      body: AppAsyncView(
        value: ref.watch(passageCatalogProvider(mode)),
        onRetry: () => ref.invalidate(passageCatalogProvider(mode)),
        builder: (data) => AppPage(
          children: [
            Text(listening ? l10n.listeningLabIntro : l10n.readingIntro),
            const SizedBox(height: AppSpacing.md),
            if (onDictation != null) ...[
              AppButton(
                label: l10n.dictationTitle,
                icon: Icons.keyboard_outlined,
                variant: AppButtonVariant.secondary,
                expand: true,
                onPressed: onDictation,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            for (final (index, passage) in data.passages.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    leading: Icon(
                      data.completed.contains(mode.sourceKey(passage.text.id))
                          ? Icons.check_circle
                          : listening
                          ? Icons.headphones
                          : Icons.article_outlined,
                      semanticLabel:
                          data.completed.contains(
                            mode.sourceKey(passage.text.id),
                          )
                          ? l10n.statusDone
                          : null,
                    ),
                    // A title can give the answers away when listening.
                    title: Text(
                      listening
                          ? l10n.recordingNumber(passage.levelCode, index + 1)
                          : passage.text.titleEn,
                    ),
                    subtitle: Text(
                      '${passage.levelCode} · '
                      '${l10n.questionCount(passage.questions.length)}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            PassageScreen(passage: passage, mode: mode),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
