/// Video lessons: YouTube videos and playlists chosen by the publisher.
library;

import 'dart:convert';

import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';

const String videoLessonsAsset = 'assets/videos/videos.json';

/// A YouTube search for English lessons at [levelCode]. YouTube chooses the
/// results, so the publisher has not checked them.
Uri youTubeSearchUri(String levelCode, {required bool inBangla}) {
  final level = levelCode == 'A0' ? 'for beginners' : '$levelCode level';
  return Uri.https('www.youtube.com', '/results', {
    'search_query': 'learn English $level${inBangla ? ' in Bangla' : ''}',
  });
}

/// Exactly one of [videoId] and [playlistId] is set. Both are checked against
/// a strict pattern, so they are safe to place in the player page.
class YouTubeSource {
  const YouTubeSource.video(String this.videoId) : playlistId = null;
  const YouTubeSource.playlist(String this.playlistId) : videoId = null;

  final String? videoId;
  final String? playlistId;

  /// The page on YouTube itself.
  Uri get watchUri => videoId != null
      ? Uri.https('www.youtube.com', '/watch', {'v': videoId})
      : Uri.https('www.youtube.com', '/playlist', {'list': playlistId});

  static final RegExp _videoId = RegExp(r'^[A-Za-z0-9_-]{11}$');
  static final RegExp _playlistId = RegExp(r'^PL[A-Za-z0-9_-]{10,80}$');

  /// Reads a video or playlist link as copied from YouTube. Null if it is not
  /// one.
  static YouTubeSource? parse(String link) {
    final uri = Uri.tryParse(link.trim());
    if (uri == null || uri.scheme != 'https') return null;
    final host = uri.host.replaceFirst(RegExp(r'^(www|m)\.'), '');
    final path = uri.pathSegments;
    final String? video;
    if (host == 'youtu.be') {
      video = path.length == 1 ? path.single : null;
    } else if (host == 'youtube.com') {
      if (path.length == 1 && path.single == 'playlist') {
        final list = uri.queryParameters['list'] ?? '';
        return _playlistId.hasMatch(list) ? YouTubeSource.playlist(list) : null;
      }
      video = path.length == 1 && path.single == 'watch'
          ? uri.queryParameters['v']
          : path.length == 2 &&
                const ['shorts', 'embed', 'live'].contains(path.first)
          ? path.last
          : null;
    } else {
      video = null;
    }
    return video != null && _videoId.hasMatch(video)
        ? YouTubeSource.video(video)
        : null;
  }
}

class VideoLesson {
  const VideoLesson({
    required this.levelCode,
    required this.title,
    required this.source,
  });

  final String levelCode;
  final LocalizedText title;
  final YouTubeSource source;
}

/// Throws [FormatException] naming the faulty entry.
List<VideoLesson> parseVideoLessons(String json) {
  final root = jsonDecode(json);
  if (root is! Map<String, Object?> || root['videos'] is! List<Object?>) {
    throw const FormatException('expected {"videos": [...]}');
  }
  final result = <VideoLesson>[];
  for (final (index, item) in (root['videos']! as List<Object?>).indexed) {
    Never fail(String problem) =>
        throw FormatException('video ${index + 1}: $problem');
    if (item is! Map<String, Object?>) fail('not an object');
    final level = item['level'];
    if (!LevelProgression.levels.contains(level)) fail('unknown level $level');
    final title = item['title'];
    final english = title is Map<String, Object?> ? title['en'] : null;
    if (english is! String || english.trim().isEmpty) fail('no English title');
    final bangla = (title! as Map<String, Object?>)['bn'];
    final url = item['url'];
    final source = url is String ? YouTubeSource.parse(url) : null;
    if (source == null) fail('not a YouTube video or playlist link: $url');
    result.add(
      VideoLesson(
        levelCode: level! as String,
        title: LocalizedText(
          en: english,
          bn: bangla is String && bangla.trim().isNotEmpty ? bangla : english,
        ),
        source: source,
      ),
    );
  }
  return result;
}
