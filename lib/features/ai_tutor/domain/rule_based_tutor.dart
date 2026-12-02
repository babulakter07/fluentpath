import 'dart:math';

import 'package:fluentpath/features/ai_tutor/domain/tutor_provider.dart';
import 'package:fluentpath/features/content/domain/content_repository.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/online_lookup/domain/online_dictionary.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:fluentpath/features/quiz/domain/answer_checker.dart';
import 'package:fluentpath/features/reading/domain/word_lookup.dart';
import 'package:fluentpath/features/writing/domain/writing_checker.dart';

/// Answers from the app's own lessons and the offline writing rules. It does
/// not generate text, and says so whenever it cannot help.
class RuleBasedTutor implements AiTutorProvider {
  RuleBasedTutor(this._content, this._corrector, {Random? random})
    : _random = random ?? Random();

  final ContentRepository _content;
  final WritingCorrector _corrector;
  final Random _random;

  @override
  bool get requiresInternet => false;

  @override
  Future<TutorReply> respond(TutorRequest request) async {
    final input = request.input.trim();
    final bn = request.inBangla;
    if (input.isEmpty && request.tool != TutorTool.quiz) {
      return TutorReply(bn ? 'কিছু একটা লিখুন।' : 'Type something first.');
    }
    return switch (request.tool) {
      TutorTool.correct => _correct(input, bn),
      TutorTool.meaning => _meaning(input, bn),
      TutorTool.grammar => _grammar(input, request.levelCode, bn),
      TutorTool.examples => _examples(input, bn),
      TutorTool.quiz => _quiz(request.levelCode, bn),
    };
  }

  TutorReply _correct(String input, bool bn) {
    final issues = _corrector.check(input);
    if (issues.isEmpty) {
      return TutorReply(
        bn
            ? 'আমার সীমিত নিয়মে কোনো সাধারণ ভুল ধরা পড়েনি। এর মানে বাক্যটি '
                  'অবশ্যই সঠিক, তা নয়।'
            : 'My limited rules found no common mistake. That does not mean '
                  'the sentence is certainly correct.',
        speak: input,
      );
    }
    final fixed = RuleBasedWritingChecker.apply(input, issues);
    final reasons = [
      for (final issue in issues)
        '• ${bn ? issue.explanation.bn : issue.explanation.en}',
    ].join('\n');
    return TutorReply(
      '${bn ? 'প্রস্তাবিত রূপ' : 'Suggested version'}:\n$fixed\n\n$reasons',
      speak: fixed,
    );
  }

  static final RegExp _bangla = RegExp('[ঀ-৿]');

  /// Exact matches only, so a look-alike word is never offered as the answer.
  Future<List<VocabularyEntry>> _find(String input) async {
    if (_bangla.hasMatch(input)) {
      return _content.searchVocabulary(query: input, limit: 5);
    }
    final lower = input.toLowerCase();
    for (final form in [lower, ...baseForms(input)]) {
      final found = await _content.searchVocabulary(query: form, limit: 20);
      final exact = [
        for (final entry in found)
          if (entry.word.toLowerCase() == form) entry,
      ];
      if (exact.isNotEmpty) return exact;
    }
    return const [];
  }

  TutorReply _notFound(String input, bool bn) => TutorReply(
    onlineTerm: searchableTerm(input),
    bn
        ? 'এই শব্দটি অ্যাপের শব্দভাণ্ডারে নেই। আমি শুধু অ্যাপের পাঠের শব্দ '
              'জানি, পুরো বাক্য অনুবাদ করতে পারি না।'
        : 'That word is not in the app\'s vocabulary. I only know words from '
              'the lessons, and I cannot translate whole sentences.',
  );

  Future<TutorReply> _meaning(String input, bool bn) async {
    final entries = await _find(input);
    if (entries.isEmpty) return _notFound(input, bn);
    return TutorReply(
      [
        for (final entry in entries)
          [
            '${entry.word}  /${entry.ipa}/  (${entry.partOfSpeech})',
            'বাংলা: ${entry.meaningBn}',
            'English: ${entry.definitionEn}',
            if (entry.synonyms.isNotEmpty)
              'Synonyms: ${entry.synonyms.join(', ')}',
            if (entry.antonyms.isNotEmpty)
              'Antonyms: ${entry.antonyms.join(', ')}',
          ].join('\n'),
      ].join('\n\n'),
      speak: entries.first.word,
    );
  }

  Future<TutorReply> _examples(String input, bool bn) async {
    final entries = await _find(input);
    if (entries.isEmpty) return _notFound(input, bn);
    return TutorReply(
      [
        for (final entry in entries)
          for (final example in entry.examples) '${example.en}\n${example.bn}',
      ].join('\n\n'),
      speak: entries.first.examples.firstOrNull?.en,
    );
  }

  static const Set<String> _fillerWords = {
    'the',
    'and',
    'for',
    'what',
    'how',
    'when',
    'why',
    'use',
    'explain',
    'about',
    'tense',
    'grammar',
  };

  Future<TutorReply> _grammar(String input, String levelCode, bool bn) async {
    final words = input
        .toLowerCase()
        .split(RegExp(r'[^a-z]+'))
        .where((word) => word.length > 2 && !_fillerWords.contains(word))
        .toList();
    final topics = await _content.grammarTopics();
    GrammarTopic? best;
    var bestScore = 0;
    for (final topic in topics) {
      final title = topic.title.en.toLowerCase();
      // Singular and plural should both match.
      final score = words
          .where((word) => title.contains(word.replaceAll(RegExp(r's$'), '')))
          .length;
      if (score > bestScore) {
        best = topic;
        bestScore = score;
      }
    }
    if (best == null) {
      final names = [for (final topic in topics) '• ${topic.title.en}'];
      return TutorReply(
        '${bn ? 'বিষয়টি খুঁজে পাইনি। আমি এগুলো ব্যাখ্যা করতে পারি' : 'I did not find that topic. I can explain these'}:\n'
        '${names.join('\n')}',
      );
    }
    // A lesson above the learner's level stays locked here too.
    final open = LevelProgression.isUnlocked(best.levelCode, levelCode);
    final locked = open
        ? ''
        : bn
        ? '\n\nএই বিষয়ের পাঠ ${best.levelCode} স্তরে খুলবে।'
        : '\n\nThe lesson for this topic unlocks at ${best.levelCode}.';
    return TutorReply(
      '${best.levelCode} · ${bn ? best.title.bn : best.title.en}\n\n'
      '${bn ? best.summary.bn : best.summary.en}$locked',
      lessonId: open ? best.lessonIds.firstOrNull : null,
    );
  }

  /// A question to think about; the answer is given below it.
  Future<TutorReply> _quiz(String levelCode, bool bn) async {
    final lessons = await _content.lessonsForLevel(levelCode);
    if (lessons.isNotEmpty) {
      final lesson = await _content.lesson(
        lessons[_random.nextInt(lessons.length)].id,
      );
      final questions = [
        for (final exercise in lesson?.practice ?? const <Exercise>[])
          if (exercise.skill != Skill.reading) exercise,
      ];
      if (questions.isNotEmpty) {
        final exercise = questions[_random.nextInt(questions.length)];
        final choices = exercise.type == ExerciseType.multipleChoice
            ? ([
                for (final option in exercise.options) option.answer,
              ]..shuffle(_random)).map((choice) => '• $choice').join('\n')
            : '';
        return TutorReply(
          '${exercise.prompt.en}\n$choices\n\n'
          '${bn ? 'আগে নিজে ভাবুন। উত্তর' : 'Think first. Answer'}: '
          '${AnswerChecker.correctAnswer(exercise)}\n'
          '${bn ? exercise.explanation.bn : exercise.explanation.en}',
          lessonId: lesson!.id,
        );
      }
    }
    return TutorReply(
      bn ? 'এই লেভেলে কোনো প্রশ্ন নেই।' : 'There are no questions yet.',
    );
  }
}
