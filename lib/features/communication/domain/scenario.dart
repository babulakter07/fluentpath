/// Scripted role-plays. The partner's lines are fixed: nothing here reads or
/// grades the learner's meaning.
library;

import 'dart:convert';

import 'package:fluentpath/features/content/domain/content_types.dart';

enum ScenarioCategory {
  daily,
  selfIntroduction,
  hrInterview,
  office,
  meeting,
  projectExplanation,
  presentation,
  clientCommunication;

  bool get isCareer => this != daily;
}

class ScenarioTurn {
  const ScenarioTurn({
    required this.partner,
    required this.partnerBn,
    required this.task,
    required this.samples,
    required this.keyPhrases,
  });

  final String partner;
  final String partnerBn;
  final LocalizedText task;
  final List<String> samples;

  /// Useful expressions; using one is a hint, not proof of a good answer.
  final List<String> keyPhrases;

  /// The key phrases that appear as whole words in [reply].
  List<String> phrasesUsedIn(String reply) {
    String simple(String value) =>
        ' ${value.toLowerCase().replaceAll(RegExp('[‘’]'), "'").replaceAll(RegExp(r"[^a-z0-9']+"), ' ').trim()} ';
    final text = simple(reply);
    return [
      for (final phrase in keyPhrases)
        if (text.contains(simple(phrase))) phrase,
    ];
  }
}

class Scenario {
  const Scenario({
    required this.id,
    required this.category,
    required this.levelCode,
    required this.title,
    required this.situation,
    required this.turns,
  });

  final String id;
  final ScenarioCategory category;
  final String levelCode;
  final LocalizedText title;
  final LocalizedText situation;
  final List<ScenarioTurn> turns;
}

const String scenariosAsset = 'assets/scenarios/scenarios.json';

/// The file ships with the app and is covered by tests.
List<Scenario> parseScenarios(String source) {
  LocalizedText text(Object? value) {
    final map = value! as Map<String, Object?>;
    return LocalizedText(en: map['en']! as String, bn: map['bn']! as String);
  }

  List<Map<String, Object?>> objects(Object? value) =>
      (value! as List<Object?>).cast<Map<String, Object?>>();

  final root = jsonDecode(source) as Map<String, Object?>;
  return [
    for (final item in objects(root['scenarios']))
      Scenario(
        id: item['id']! as String,
        category: ScenarioCategory.values.byName(item['category']! as String),
        levelCode: item['levelCode']! as String,
        title: text(item['title']),
        situation: text(item['situation']),
        turns: [
          for (final turn in objects(item['turns']))
            ScenarioTurn(
              partner: turn['partner']! as String,
              partnerBn: turn['partnerBn']! as String,
              task: text(turn['task']),
              samples: (turn['samples']! as List<Object?>).cast<String>(),
              keyPhrases: (turn['keyPhrases']! as List<Object?>).cast<String>(),
            ),
        ],
      ),
  ];
}
