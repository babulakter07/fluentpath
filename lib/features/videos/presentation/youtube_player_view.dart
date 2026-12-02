import 'dart:async';

import 'package:fluentpath/features/online_lookup/data/online_lookup_providers.dart';
import 'package:fluentpath/features/videos/domain/player_page.dart';
import 'package:fluentpath/features/videos/domain/video_lesson.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// YouTube's player in a web view. Nothing is drawn over it, as YouTube
/// requires.
class YouTubePlayerView extends ConsumerStatefulWidget {
  const YouTubePlayerView({required this.source, super.key});

  final YouTubeSource source;

  @override
  ConsumerState<YouTubePlayerView> createState() => _YouTubePlayerViewState();
}

class _YouTubePlayerViewState extends ConsumerState<YouTubePlayerView> {
  late final WebViewController _web;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    final openLink = ref.read(linkOpenerProvider);
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            // The player loads in frames. Anything that would replace this
            // page, such as the YouTube logo, opens outside the app.
            if (!request.isMainFrame ||
                request.url.startsWith(youTubeClientId) ||
                request.url == 'about:blank') {
              return NavigationDecision.navigate;
            }
            final uri = Uri.tryParse(request.url);
            if (uri != null && uri.scheme == 'https') unawaited(openLink(uri));
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadHtmlString(playerPage(widget.source), baseUrl: youTubeClientId);
    // YouTube does not allow playback while the app is not in view.
    _lifecycle = AppLifecycleListener(onInactive: _pause, onHide: _pause);
  }

  void _pause() =>
      unawaited(_web.runJavaScript(pauseVideoScript).catchError((Object _) {}));

  @override
  void dispose() {
    _lifecycle.dispose();
    // Stops the sound at once rather than when the web view is collected.
    unawaited(_web.loadRequest(Uri.parse('about:blank')));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _web);
}
