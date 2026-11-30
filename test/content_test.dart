import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/content/math_generator.dart';
import 'package:lernzeit/content/question_bank.dart';
import 'package:lernzeit/content/values_content.dart';
import 'package:lernzeit/content/vocabulary.dart';
import 'package:lernzeit/l10n/app_localizations.dart';
import 'package:lernzeit/models/subject.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('MathGenerator', () {
    int eval(MathTask t) => switch (t.op) {
      '+' => t.a + t.b,
      '−' => t.a - t.b,
      '×' => t.a * t.b,
      '÷' => t.a ~/ t.b,
      _ => throw StateError(t.op),
    };

    test('tasks are correct and stay in the level range', () {
      final gen = MathGenerator(Random(1));
      const maxResult = {1: 10, 2: 10, 3: 20, 4: 100, 5: 100, 6: 10};
      for (var level = 1; level <= 6; level++) {
        for (var i = 0; i < 500; i++) {
          final t = gen.task(level);
          expect(eval(t), t.result, reason: t.expression);
          expect(t.result, inInclusiveRange(0, maxResult[level]!), reason: t.expression);
          expect(t.a, greaterThanOrEqualTo(0));
          if (t.op == '÷') expect(t.a % t.b, 0, reason: 'division must be exact');
        }
      }
    });

    test('options are four unique non-negative numbers incl. the answer', () {
      final gen = MathGenerator(Random(2));
      for (var correct = 0; correct <= 100; correct++) {
        final (opts, index) = gen.options(correct);
        expect(opts, hasLength(4));
        expect(opts.toSet(), hasLength(4));
        expect(opts[index], correct);
        expect(opts.every((o) => o >= 0), isTrue);
      }
    });

    test('a round has 10 questions', () {
      final round = MathGenerator(Random(3)).round(1, prompt: 'p');
      expect(round, hasLength(MathGenerator.questionsPerRound));
    });
  });

  group('static content', () {
    test('every values item is complete in all languages', () {
      expect(valuesLevels, hasLength(Subject.religion.levelCount));
      for (final level in valuesLevels) {
        expect(level, isNotEmpty);
        for (final item in level) {
          final texts = [item.situation, item.lesson, ...item.options];
          for (final t in texts) {
            expect(t.all.every((s) => s.trim().isNotEmpty), isTrue);
          }
          for (final lang in ['tr', 'de', 'en']) {
            final opts = item.options.map((o) => o.resolve(lang)).toSet();
            expect(opts, hasLength(item.options.length), reason: 'duplicate option ($lang)');
          }
        }
      }
    });

    test('vocabulary levels match subject level counts and are unique', () {
      expect(vocabularyLevels, hasLength(Subject.german.levelCount));
      expect(vocabularyLevels, hasLength(Subject.english.levelCount));
      for (final level in vocabularyLevels) {
        expect(level.length, greaterThanOrEqualTo(4));
        for (final lang in ['de', 'en', 'tr']) {
          expect(level.map((v) => v.inLanguage(lang)).toSet(), hasLength(level.length));
        }
        expect(level.map((v) => v.emoji).toSet(), hasLength(level.length));
      }
    });
  });

  group('QuestionBank', () {
    for (final code in ['tr', 'de', 'en']) {
      test('builds valid rounds for every subject and level ($code)', () {
        final l = lookupAppLocalizations(Locale(code));
        final bank = QuestionBank(random: Random(4));
        for (final subject in Subject.values) {
          for (var level = 1; level <= subject.levelCount; level++) {
            final round = bank.build(subject: subject, level: level, l: l);
            expect(round, isNotEmpty, reason: '$subject $level');
            for (final q in round) {
              expect(q.options.length, greaterThanOrEqualTo(3));
              expect(q.options.toSet(), hasLength(q.options.length));
              expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1));
              expect(q.prompt, isNotEmpty);
            }
          }
        }
      });
    }

    test('rejects invalid levels', () {
      final l = lookupAppLocalizations(const Locale('en'));
      expect(() => QuestionBank().build(subject: Subject.german, level: 6, l: l), throwsRangeError);
    });

    test('star thresholds', () {
      expect(QuestionBank.starsFor(10, 10), 3);
      expect(QuestionBank.starsFor(9, 10), 3);
      expect(QuestionBank.starsFor(8, 10), 2);
      expect(QuestionBank.starsFor(7, 10), 2);
      expect(QuestionBank.starsFor(5, 10), 1);
      expect(QuestionBank.starsFor(4, 10), 0);
      expect(QuestionBank.starsFor(0, 0), 0);
    });
  });
}
