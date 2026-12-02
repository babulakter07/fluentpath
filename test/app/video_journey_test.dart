import 'dart:async';

import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/settings/domain/app_settings.dart';
import 'package:fluentpath/features/videos/domain/player_page.dart';
import 'package:fluentpath/features/videos/domain/video_lesson.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

const _videos = [
  VideoLesson(
    levelCode: 'B2',
    title: LocalizedText(en: 'A harder talk', bn: 'কঠিন আলোচনা'),
    source: YouTubeSource.playlist('PLabcDEF12345'),
  ),
  VideoLesson(
    levelCode: 'A1',
    title: LocalizedText(en: 'Daily routines', bn: 'দৈনন্দিন রুটিন'),
    source: YouTubeSource.video('abcDEF12_-x'),
  ),
];

void main() {
  Future<void> openVideos(WidgetTester tester) async {
    unawaited(tester.element(find.byType(NavigationBar)).push<void>('/videos'));
    await tester.pumpAndSettle();
  }

  testWidgets('with no videos it says so and can open YouTube', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await openVideos(tester);
    expect(find.text('No videos yet'), findsOneWidget);

    await tester.ensureVisible(find.text('Open YouTube'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open YouTube'));
    await tester.pumpAndSettle();

    final link = app.openedLinks.single;
    expect(link.host, 'www.youtube.com');
    // The test learner is at A1 and uses English explanations.
    expect(link.queryParameters['search_query'], 'learn English A1 level');
  });

  testWidgets('the practice screen offers video lessons', (tester) async {
    await TestApp().pump(tester);
    await tester.tap(tab('Practice'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Video lessons'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Video lessons'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Video lessons'));
    await tester.pumpAndSettle();
    expect(find.text('No videos yet'), findsOneWidget);
  });

  testWidgets('own level comes first, and a video opens the player', (
    tester,
  ) async {
    final app = TestApp()..videos = _videos;
    await app.pump(tester);
    await openVideos(tester);

    expect(
      tester.getTopLeft(find.text('Daily routines')).dy,
      lessThan(tester.getTopLeft(find.text('A harder talk')).dy),
    );
    expect(find.text('B2 · above your level'), findsOneWidget);

    // Also offered above a filled list.
    expect(find.text('Open YouTube'), findsOneWidget);

    await tester.tap(find.text('Daily routines'));
    await tester.pumpAndSettle();
    expect(find.text('player abcDEF12_-x'), findsOneWidget);

    await tester.ensureVisible(find.text('Open in YouTube'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open in YouTube'));
    await tester.pumpAndSettle();
    expect(app.openedLinks.single.queryParameters['v'], 'abcDEF12_-x');
  });

  for (final language in ExplanationLanguage.values) {
    testWidgets(
      'the player keeps its minimum size on a small phone, ${language.name}',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final app = TestApp(
          settings: InMemorySettingsRepository(
            AppSettings(explanationLanguage: language),
          ),
        )..videos = _videos;
        await app.pump(tester);
        await openVideos(tester);
        expect(tester.takeException(), isNull);

        await tester.scrollUntilVisible(
          find.byType(ListTile),
          150,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(find.byType(ListTile).first);
        await tester.pumpAndSettle();
        await tester.tap(find.byType(ListTile).first);
        await tester.pumpAndSettle();

        final size = tester.getSize(find.byKey(const Key('fake-player')));
        expect(size.width, greaterThanOrEqualTo(minimumPlayerSide));
        expect(size.height, greaterThanOrEqualTo(minimumPlayerSide));
        expect(tester.takeException(), isNull);
      },
    );
  }
}
