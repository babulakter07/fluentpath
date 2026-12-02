import 'dart:math';

import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/online_lookup/data/online_lookup_providers.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:fluentpath/features/videos/data/video_providers.dart';
import 'package:fluentpath/features/videos/domain/player_page.dart';
import 'package:fluentpath/features/videos/domain/video_lesson.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Videos grouped by level: the learner's own first, then the others. All are
/// open, and harder ones are labelled.
class VideoListScreen extends ConsumerWidget {
  const VideoListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final level = ref.watch(currentProfileProvider).value?.levelCode;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.videosTitle)),
      body: AppAsyncView(
        value: ref.watch(videoLessonsProvider),
        onRetry: () => ref.invalidate(videoLessonsProvider),
        builder: (videos) {
          if (level == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (videos.isEmpty) {
            return AppEmptyState(
              icon: Icons.video_library_outlined,
              title: l10n.videosEmptyTitle,
              message: l10n.videosEmptyMessage,
              action: _YouTubeSearchButton(levelCode: level),
            );
          }
          final levels = [
            level,
            ...LevelProgression.levels.where((other) => other != level),
          ];
          return AppPage(
            children: [
              Text(l10n.videosNotice),
              const SizedBox(height: AppSpacing.md),
              _YouTubeSearchButton(levelCode: level),
              for (final code in levels)
                if (videos.any((video) => video.levelCode == code)) ...[
                  AppSectionTitle(
                    LevelProgression.isUnlocked(code, level)
                        ? code
                        : '$code · ${l10n.aboveYourLevel}',
                  ),
                  for (final video in videos)
                    if (video.levelCode == code)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: AppCard(
                          padding: EdgeInsets.zero,
                          child: ListTile(
                            leading: Icon(
                              video.source.playlistId == null
                                  ? Icons.play_circle_outline
                                  : Icons.playlist_play,
                            ),
                            title: Text(context.explain(video.title)),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => VideoPlayerScreen(video: video),
                              ),
                            ),
                          ),
                        ),
                      ),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _YouTubeSearchButton extends ConsumerWidget {
  const _YouTubeSearchButton({required this.levelCode});

  final String levelCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AppButton(
      label: l10n.openYouTube,
      icon: Icons.open_in_new,
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        final uri = youTubeSearchUri(
          levelCode,
          inBangla: context.explainsInBangla,
        );
        if (!await ref.read(linkOpenerProvider)(uri)) {
          messenger.showSnackBar(SnackBar(content: Text(l10n.linkFailed)));
        }
      },
    );
  }
}

class VideoPlayerScreen extends ConsumerStatefulWidget {
  const VideoPlayerScreen({required this.video, super.key});

  final VideoLesson video;

  @override
  ConsumerState<VideoPlayerScreen> createState() => _VideoPlayerState();
}

class _VideoPlayerState extends ConsumerState<VideoPlayerScreen> {
  /// A new value builds the player again.
  int _attempt = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final video = widget.video;
    return Scaffold(
      appBar: AppBar(title: Text(context.explain(video.title))),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // 16:9, but never below YouTube's smallest size.
            final height = max(
              minimumPlayerSide,
              min(constraints.maxWidth * 9 / 16, constraints.maxHeight),
            );
            return ListView(
              children: [
                SizedBox(
                  height: height,
                  child: KeyedSubtree(
                    key: ValueKey(_attempt),
                    child: ref.watch(youTubePlayerProvider)(video.source),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.videoHelp),
                      const SizedBox(height: AppSpacing.md),
                      AppButton(
                        label: l10n.videoReload,
                        icon: Icons.refresh,
                        variant: AppButtonVariant.secondary,
                        expand: true,
                        onPressed: () => setState(() => _attempt++),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppButton(
                        label: l10n.openInYouTube,
                        icon: Icons.open_in_new,
                        expand: true,
                        onPressed: () => _openInYouTube(video.source),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _openInYouTube(YouTubeSource source) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).linkFailed;
    // Rebuilt so that the video does not keep playing behind YouTube.
    setState(() => _attempt++);
    if (!await ref.read(linkOpenerProvider)(source.watchUri)) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }
}
