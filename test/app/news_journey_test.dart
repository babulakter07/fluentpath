import 'dart:async';
import 'dart:convert';

import 'package:fluentpath/features/news/domain/news_models.dart';
import 'package:fluentpath/features/news/presentation/news_word_sheet.dart';
import 'package:fluentpath/features/online_lookup/domain/online_dictionary.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

const _link = 'https://www.thedailystar.net/news/story-1';

const _feed =
    '''<?xml version="1.0"?><rss version="2.0"><channel>
<item><title>Ministers promise cheaper rice</title><link>$_link</link>
<description>Prices fell this week.</description>
<pubDate>Wed, 02 Dec 2026 10:00:00 GMT</pubDate></item>
</channel></rss>''';

final _page =
    '<html><body><article>'
    '<p>The government will cut the price of rice from next month, '
    'ministers said on Tuesday.</p>'
    '<p>Traders welcomed the decision but asked for clear rules, saying that '
    'markets need time to adjust to the change in policy.</p>'
    '<p>Farmers across the country have complained about low prices for their '
    'harvest during the past two years.</p>'
    '<p>Analysts said the new policy could reduce household costs across the '
    'whole country if the supply of rice stays steady during the winter.</p>'
    '</article></body></html>';

const _found = LookupFound(
  OnlineWord(
    english: 'government',
    phonetic: '/ˈɡʌvənmənt/',
    bangla: 'সরকার',
    meanings: [
      OnlineMeaning('noun', [
        OnlineDefinition('The group that rules a country.'),
      ]),
    ],
    examples: [
      ExampleSentence(
        'The government lightened taxes.',
        'সরকার আয়কর শিথিল করেছে।',
      ),
    ],
  ),
);

void main() {
  Future<void> openNews(WidgetTester tester) async {
    unawaited(tester.element(find.byType(NavigationBar)).push<void>('/news'));
    await tester.pumpAndSettle();
  }

  TestApp online() {
    final app = TestApp();
    app.web[newsSources.first.feed.toString()] = (status: 200, body: _feed);
    app.web[_link] = (status: 200, body: _page);
    app.online.answers['government'] = _found;
    return app;
  }

  testWidgets('the practice screen offers news reading', (tester) async {
    await TestApp().pump(tester);
    await tester.tap(tab('Practice'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('News reading'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('News reading'), findsOneWidget);
  });

  testWidgets('offline, the list says so and can be retried', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await openNews(tester);
    expect(
      find.text('No internet connection. Connect and try again.'),
      findsOneWidget,
    );

    app.web[newsSources.first.feed.toString()] = (status: 200, body: _feed);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Ministers promise cheaper rice'), findsOneWidget);
  });

  testWidgets('a tapped word shows its Bangla meaning and how to use it', (
    tester,
  ) async {
    final app = online();
    await app.pump(tester);
    await openNews(tester);

    expect(find.text('Bangladesh'), findsOneWidget);
    expect(find.text('International'), findsOneWidget);
    expect(find.text('Prothom Alo English'), findsOneWidget);

    await tester.tap(find.text('Ministers promise cheaper rice'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Traders welcomed', findRichText: true),
      findsOneWidget,
    );

    // Tapping "government" in the first paragraph.
    final paragraph = find.textContaining(
      'The government will cut',
      findRichText: true,
    );
    await _tapWord(tester, paragraph, 'government');
    await tester.pumpAndSettle();

    expect(find.text('সরকার'), findsOneWidget);
    expect(find.text('How to use it in a sentence'), findsOneWidget);
    expect(find.text('The government lightened taxes.'), findsOneWidget);
    expect(find.text('সরকার আয়কর শিথিল করেছে।'), findsOneWidget);
    expect(app.online.asked, contains('government'));

    // The sentence it came from, with a translation on request.
    expect(find.text('The sentence in this article'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(NewsWordPanel),
        matching: find.text(
          'The government will cut the price of rice from next month, '
          'ministers said on Tuesday.',
        ),
      ),
      findsOneWidget,
    );
    app.web['api.mymemory.translated.net'] = (
      status: 200,
      body: jsonEncode({
        'responseData': {
          'translatedText': 'সরকার আগামী মাস থেকে চালের দাম কমাবে।',
        },
        'responseStatus': 200,
      }),
    );
    await tester.ensureVisible(find.text('Show Bangla translation'));
    await tester.tap(find.text('Show Bangla translation'));
    await tester.pumpAndSettle();
    expect(find.text('সরকার আগামী মাস থেকে চালের দাম কমাবে।'), findsOneWidget);

    // The article stays visible, so another word can be tapped.
    final paragraph2 = find.textContaining(
      'Traders welcomed',
      findRichText: true,
    );
    expect(paragraph2, findsOneWidget);
    await _tapWord(tester, paragraph2, 'Traders');
    await tester.pumpAndSettle();
    expect(find.byType(NewsWordPanel), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(NewsWordPanel),
        matching: find.text('Traders'),
      ),
      findsOneWidget,
    );

    // The panel is small, and the X closes it.
    final screen = tester.getSize(find.byType(Scaffold).last).height;
    expect(
      tester.getSize(find.byType(NewsWordPanel)).height,
      lessThanOrEqualTo(screen * 0.42 + 1),
    );
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(NewsWordPanel), findsNothing);
    expect(paragraph2, findsOneWidget);
  });
}

/// Taps [word] inside the rich text found by [finder].
Future<void> _tapWord(WidgetTester tester, Finder finder, String word) async {
  final render = tester.renderObject<RenderParagraph>(finder);
  final text = render.text.toPlainText();
  final start = text.indexOf(word);
  final boxes = render.getBoxesForSelection(
    TextSelection(baseOffset: start, extentOffset: start + word.length),
  );
  final center = render.localToGlobal(boxes.first.toRect().center);
  await tester.tapAt(center);
}
