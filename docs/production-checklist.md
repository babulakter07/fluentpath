# Production readiness checklist

## Done

- Release signing: `android/upload-keystore.jks` and `android/key.properties`
  exist on the development machine. Git ignores both. **Back them up somewhere
  private. Without them, an installed or published app cannot be updated.** With
  Play App Signing, a lost upload key can be reset through Google; copies
  installed directly from an APK cannot.
- Signed APKs and an app bundle build.
- `flutter analyze` is clean and `flutter test` passes, including automated
  checks of tap-target size, control labels and text contrast.
- AI review of content and an independent AI code review, with fixes.

## Needed before a public release

- [ ] Test on real devices (list below).
- [ ] Human review of all lessons, translations, IPA, CEFR levels, placement
      questions, writing tasks, role-plays and the app's Bangla text. See
      [content](content.md).
- [ ] Confirm the application ID (`com.fluentpath.fluentpath`). It cannot
      change after publishing.
- [ ] Complete and host the [privacy policy](privacy-policy.md), and fill in the
      Play data safety form. Searched words are sent to outside services.
- [ ] Check the current terms and limits of the Free Dictionary API, MyMemory
      and Tatoeba for your use. All are free services with no uptime guarantee,
      and MyMemory limits free use per day.
- [ ] News reading: check each publisher's terms for showing feed text in an
      app (feed addresses are in `lib/features/news/domain/news_models.dart`),
      and confirm the feeds still work, because publishers change them. Article
      text is read from the page's `article` element, so a redesign can reduce
      it to the feed's short text.
- [ ] Prepare the Play listing: description, screenshots, feature graphic,
      content rating and target audience.
- [ ] Follow Google Play's testing requirements for your developer account
      before applying for production access.

## Device tests

Not run: no phone or emulator was available during development. Test the
**release** APK, because code shrinking applies only to release builds.

- [ ] Install over version 1.0.0 (debug-signed upgrade APK): progress is kept
      and the new lessons appear.
- [ ] Back up, uninstall, install the release APK, restore.
- [ ] Fresh install: onboarding, one lesson, close, reopen.
- [ ] Text-to-speech, speech recognition, record and play back. Leaving a screen
      stops the audio.
- [ ] Reminders: permission prompt, delivery at the right local time, delivery
      after restarting the phone, quiet hours.
- [ ] Do some study, press Home, swipe the app away: study time is kept.
- [ ] Online word search: search a word the app lacks with the internet on and
      off; open Google, ChatGPT and Gemini.
- [ ] Video lessons: a video and a playlist play; sound stops on leaving the
      screen or the app; offline behaviour; the YouTube logo opens outside the
      app.
- [ ] Splash screen, light and dark, on Android 12+ and older.
- [ ] Bangla and English with large text.
- [ ] TalkBack pass.
- [ ] Performance on a low-end phone.
- [ ] `flutter test integration_test` on a device without progress to keep.

- [ ] [Add video lessons](videos.md), or remove the tile before publishing. Check
      YouTube's current terms, and Play's rules if children are an audience.

## Known limits

- Android's release lint check is off (`android/app/build.gradle.kts`): lint
  crashes on JDK 17 in `webview_flutter_android`. Try it again with JDK 21 or a
  newer lint, and turn it back on.
- The course is compact: 6 lessons per level are not enough on their own to
  complete a CEFR level.
- No downloadable recorded audio (listening uses the phone's voice), and no
  online AI. The tutor and writing checker are rules.
- `flutter_tts` 4.2.5, the latest version, applies the Kotlin Gradle Plugin,
  which a future Flutter version will reject. Check before upgrading Flutter.
- iOS has not been built or tested.
- The backup file is not encrypted.
