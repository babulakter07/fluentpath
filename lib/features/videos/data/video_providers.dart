import 'package:fluentpath/features/videos/domain/video_lesson.dart';
import 'package:fluentpath/features/videos/presentation/youtube_player_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final videoLessonsProvider = FutureProvider<List<VideoLesson>>(
  (ref) async =>
      parseVideoLessons(await rootBundle.loadString(videoLessonsAsset)),
);

/// Builds the player. Tests replace it, as a web view needs a real device.
final youTubePlayerProvider = Provider<Widget Function(YouTubeSource source)>(
  (ref) =>
      (source) => YouTubePlayerView(source: source),
);
