import 'dart:convert';

import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/writing/domain/writing_repository.dart';

class WritingPrompt {
  const WritingPrompt({
    required this.id,
    required this.levelCode,
    required this.kind,
    required this.title,
    required this.task,
    required this.minimumWords,
    required this.checklist,
    required this.modelAnswer,
  });

  final String id;
  final String levelCode;
  final WritingKind kind;
  final LocalizedText title;
  final LocalizedText task;
  final int minimumWords;

  /// Things the learner checks, because the offline checker cannot.
  final List<LocalizedText> checklist;
  final String modelAnswer;
}

const String writingPromptsAsset = 'assets/writing/prompts.json';

/// The file ships with the app and is covered by tests, so a bad shape is a
/// programming error and simply throws.
List<WritingPrompt> parseWritingPrompts(String source) {
  LocalizedText text(Object? value) {
    final map = value! as Map<String, Object?>;
    return LocalizedText(en: map['en']! as String, bn: map['bn']! as String);
  }

  final root = jsonDecode(source) as Map<String, Object?>;
  return [
    for (final item
        in (root['prompts']! as List<Object?>).cast<Map<String, Object?>>())
      WritingPrompt(
        id: item['id']! as String,
        levelCode: item['levelCode']! as String,
        kind: WritingKind.values.byName(item['kind']! as String),
        title: text(item['title']),
        task: text(item['task']),
        minimumWords: item['minimumWords']! as int,
        checklist: [
          for (final line in item['checklist']! as List<Object?>) text(line),
        ],
        modelAnswer: item['modelAnswer']! as String,
      ),
  ];
}
