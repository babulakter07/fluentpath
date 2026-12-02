import 'dart:io';

import 'package:fluentpath/features/videos/domain/player_page.dart';
import 'package:fluentpath/features/videos/domain/video_lesson.dart';
import 'package:flutter_test/flutter_test.dart';

// A made-up ID with the right shape. No test contacts YouTube.
const _id = 'abcDEF12_-x';
const _list = 'PLabcDEF12345';

void main() {
  test('reads the links YouTube gives', () {
    for (final link in [
      'https://www.youtube.com/watch?v=$_id',
      'https://youtube.com/watch?v=$_id&t=30s',
      'https://m.youtube.com/watch?v=$_id&list=$_list',
      'https://youtu.be/$_id?si=share',
      'https://www.youtube.com/shorts/$_id',
      'https://www.youtube.com/live/$_id',
      'https://www.youtube.com/embed/$_id',
    ]) {
      expect(YouTubeSource.parse(link)?.videoId, _id, reason: link);
    }
    expect(
      YouTubeSource.parse('https://www.youtube.com/playlist?list=$_list')
          ?.playlistId,
      _list,
    );
  });

  test('the YouTube search suits the level and language', () {
    String query(String level, {bool bangla = false}) => youTubeSearchUri(
      level,
      inBangla: bangla,
    ).queryParameters['search_query']!;

    expect(query('B1'), 'learn English B1 level');
    expect(query('A0', bangla: true), 'learn English for beginners in Bangla');
  });

  test('refuses other links and anything that could break the page', () {
    for (final link in [
      '',
      'not a link',
      'http://www.youtube.com/watch?v=$_id',
      'https://example.com/watch?v=$_id',
      'https://youtube.com.example.com/watch?v=$_id',
      'https://www.youtube.com/watch?v=short',
      "https://www.youtube.com/watch?v=');alert(1",
      'https://www.youtube.com/playlist?list=nope',
      'https://www.youtube.com/@somechannel',
    ]) {
      expect(YouTubeSource.parse(link), isNull, reason: link);
    }
  });

  test('the bundled list is valid', () {
    expect(
      () => parseVideoLessons(File(videoLessonsAsset).readAsStringSync()),
      returnsNormally,
    );
  });

  test('a faulty entry is named', () {
    expect(
      () => parseVideoLessons(
        '{"videos":[{"level":"Z9","title":{"en":"x"},"url":""}]}',
      ),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('video 1: unknown level'),
        ),
      ),
    );
  });

  test('the player page identifies the app and never autoplays', () {
    final applicationId = RegExp(
      r'applicationId = "([^"]+)"',
    ).firstMatch(File('android/app/build.gradle.kts').readAsStringSync())![1];
    expect(youTubeClientId, 'https://$applicationId');

    final video = playerPage(const YouTubeSource.video(_id));
    expect(video, contains("videoId: '$_id'"));
    expect(video, contains('https://www.youtube.com/iframe_api'));
    expect(video, contains("origin: '$youTubeClientId'"));
    expect(video, isNot(contains('autoplay')));

    final list = playerPage(const YouTubeSource.playlist(_list));
    expect(list, contains("listType: 'playlist', list: '$_list'"));
    expect(list, isNot(contains('videoId')));
  });
}
