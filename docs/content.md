# Learning content

## Review status

**The starter content has not been reviewed by a human editor.** It was written
during development. Before release, a qualified reviewer fluent in English and
Bangla must check the English, the Bangla, the IPA and the CEFR level of every
item. Automated validation checks structure only, never language accuracy.

## What is included

One lesson for each level (A0 to C1), each with an explanation, examples, a
common mistake, vocabulary, three practice exercises, three assessment
exercises and a reading passage. This is enough to build and test the lesson
engine. It is not a course.

## Format

`assets/content/manifest.json` lists the packs. Each pack is one JSON file with
`formatVersion` 1; `assets/content/starter_a0.json` is the reference example.

- IDs are lowercase words joined by hyphens, unique across all packs.
- `ipa` is General American, without slashes.
- Section `kind`: `explanation`, `example`, `commonMistake`. For examples and
  mistakes, `en` is the correct sentence. Only `commonMistake` has `incorrect`.
- Exercise `type`: `multipleChoice` (`options`, exactly one correct) or
  `fillBlank` (`acceptedAnswers`; the English prompt contains `___`).
- Vocabulary and grammar topics referenced by a lesson must be in the same pack.

## Updating content

1. Edit the pack and **increase its `contentVersion`**. Without that, devices
   that already imported the pack will not change.
2. **Never change or reuse an ID.** Learner history points at IDs.
3. If a question's meaning or correct answer changes, give it a new ID so old
   answers are not read against the new question.
4. To remove an item, delete it from the pack. It is marked retired on devices,
   not deleted.
5. Run `flutter test`; it validates every bundled pack.

All packs are validated and imported in one transaction at startup. If anything
is invalid, nothing changes.

## Not yet implemented

Importing packs from outside the app bundle, checksums for downloaded packs,
audio files, and conversation scenarios.
