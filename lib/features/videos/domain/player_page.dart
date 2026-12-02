/// The page that holds YouTube's official IFrame player.
library;

import 'package:fluentpath/features/videos/domain/video_lesson.dart';

/// How the app identifies itself to YouTube, which requires it: `https://`
/// followed by the Android application ID. It is sent as the HTTP Referer
/// because the page is loaded with this as its base address.
/// https://developers.google.com/youtube/terms/required-minimum-functionality
const String youTubeClientId = 'https://com.fluentpath.fluentpath';

/// YouTube requires the player to be at least this tall and wide.
const double minimumPlayerSide = 200;

String playerPage(YouTubeSource source) {
  final video = source.videoId == null ? '' : "videoId: '${source.videoId}',";
  final list = source.playlistId == null
      ? ''
      : "listType: 'playlist', list: '${source.playlistId}',";
  // No autoplay. Full screen is off because the web view cannot show it.
  return '''
<!DOCTYPE html>
<html>
<head>
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="referrer" content="strict-origin-when-cross-origin">
<style>html, body, #player { margin: 0; width: 100%; height: 100%; background: #000; }</style>
</head>
<body>
<div id="player"></div>
<script src="https://www.youtube.com/iframe_api"></script>
<script>
var player;
function onYouTubeIframeAPIReady() {
  player = new YT.Player('player', {
    width: '100%', height: '100%', $video
    playerVars: { $list playsinline: 1, fs: 0, origin: '$youTubeClientId' }
  });
}
</script>
</body>
</html>
''';
}

const String pauseVideoScript =
    'if (window.player && player.pauseVideo) player.pauseVideo();';
