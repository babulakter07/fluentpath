# Learning content

## Review status

**No human has reviewed the learning content.** AI wrote it, and in version
1.1.0 separate AI reviewers checked the lessons, placement test, writing tasks,
role-plays and the app's Bangla text, and fixed the errors they found. That is
not a substitute for a person. Before a public release, a qualified reviewer
fluent in English and Bangla should check all of it. Known questions for them:

- The B2 part of the placement test looks easy and may place learners too high.
  Only one of its 20 questions tests vocabulary.
- IPA (written in a General American style) and CEFR levels are unverified.
- Bangla terminology, for example স্তর for "level".
- Some A0 and A1 reading questions nearly repeat a sentence of the passage.

## What is included

Six lessons for each level (A0 to C1): 36 lessons, 229 words and 408 exercises.
Each lesson has explanations, examples, common mistakes, vocabulary, practice,
an assessment and a reading passage with at least two `reading` questions. The
Reading Academy and Listening Lab reuse those passages and questions, so
`reading` questions must be answerable from the passage, and no other question
may depend on it.

This is a compact course. It is not enough on its own to take a learner through
a whole CEFR level.

Other bundled content, not imported into the database:

| File | Content |
|---|---|
| `assets/writing/prompts.json` | Writing tasks with checklists and sample answers |
| `assets/scenarios/scenarios.json` | Scripted conversation and Career English role-plays |

Completion of a passage or role-play is stored by its ID, so do not change or
reuse those IDs either. Tests check that the offline writing checker flags
nothing in the bundled correct English.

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
and recorded audio files.
