import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/data/progress_repository.dart';
import 'package:lernzeit/models/curriculum.dart';
import 'package:lernzeit/models/week_plan.dart';
import 'package:lernzeit/screens/learn/quiz_game_screen.dart';
import 'package:lernzeit/services/audio_service.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

WeekTopic bundledWeek(int n) => WeekTopic.fromJson(
  jsonDecode(File('assets/content/weeks/religion-islam-vs2-w0$n.json').readAsStringSync()),
);

void main() {
  group('QuizBuilder', () {
    test('uses the week\'s own quiz questions (the pilot weeks have 8)', () {
      for (final n in [1, 2, 3]) {
        final week = bundledWeek(n);
        expect(week.quiz, hasLength(8), reason: week.id);
        final q = QuizBuilder.build(week, random: Random(1));
        // The own 8 questions, filled up from Übungen and concepts to 10.
        expect(q, hasLength(QuizBuilder.maxQuestions));
        expect(q.map((e) => e.id), containsAll(week.quiz.map((e) => e.id)));
        expect(q.every((e) => e is MultipleChoiceExercise || e is TrueFalseExercise), isTrue);
      }
    });

    test('every week of every grade has at least 5 different quiz questions', () {
      final files = [
        ...Directory('assets/content/weeks').listSync(),
        ...Directory('content/weeks').listSync(),
      ].whereType<File>().where((f) => f.path.endsWith('.json'));
      var count = 0;
      final short = <String>[];
      for (final f in files) {
        final week = WeekTopic.fromJson(jsonDecode(f.readAsStringSync()));
        final q = QuizBuilder.build(week, random: Random(1));
        if (q.length < 5) short.add('${week.id}:${q.length}');
        String text(Exercise e) => switch (e) {
          MultipleChoiceExercise(:final prompt) => prompt.de,
          TrueFalseExercise(:final statement) => statement.de,
          _ => e.id,
        };
        expect(
          q.map(text).toSet(),
          hasLength(q.length),
          reason: 'duplicate question in ${week.id}',
        );
        count++;
      }
      expect(short, isEmpty);
      expect(count, 8 * 39);
    });

    test('without a quiz, questions come from Übungen and concepts', () {
      final week = WeekTopic.fromJson({
        'id': 'w',
        'courseId': 'c',
        'week': 1,
        'title': {'de': 'T'},
        'materials': [
          {
            'id': 'a',
            'type': 'concept',
            'term': {'de': 'Salam'},
            'explanation': {'de': 'Frieden'},
          },
          {
            'id': 'b',
            'type': 'concept',
            'term': {'de': 'Dua'},
            'explanation': {'de': 'Bittgebet'},
          },
        ],
        'exercises': [
          {
            'id': 'tf',
            'type': 'trueFalse',
            'statement': {'de': 'S'},
            'correct': true,
          },
          {
            'id': 'm',
            'type': 'matching',
            'prompt': {'de': 'P'},
            'pairs': [
              {
                'left': {'de': 'L1'},
                'right': {'de': 'R1'},
              },
              {
                'left': {'de': 'L2'},
                'right': {'de': 'R2'},
              },
            ],
          },
        ],
      });
      final q = QuizBuilder.build(week, random: Random(1));
      // 1 true/false + 2 from the matching pairs + 2 × 2 from the concepts.
      expect(q, hasLength(7));
      final concept = q.whereType<MultipleChoiceExercise>().firstWhere((e) => e.id == 'concept-a');
      expect(concept.prompt.de, 'Was bedeutet „Salam“?');
      expect(concept.options[concept.correct].de, 'Frieden');
      final pair = q.whereType<MultipleChoiceExercise>().firstWhere((e) => e.id == 'm-q1');
      expect(pair.options[pair.correct].de, 'R2');
    });
  });

  group('QuizGame', () {
    final questions = bundledWeek(1).quiz;

    test('fast right answers earn more points; a streak adds a bonus', () {
      final game = QuizGame(questions);
      final fast = game.answer(correct: true, elapsed: Duration.zero);
      expect(fast, 1000);
      game.next();
      final slow = game.answer(correct: true, elapsed: const Duration(seconds: 20));
      expect(slow, 500 + 100, reason: 'no speed bonus, streak of 1');
      game.next();
      expect(game.answer(correct: false, elapsed: Duration.zero), 0);
      expect(game.streak, 0);
      expect(game.bestStreak, 2);
    });

    test('Lernziel reached from 70 %', () {
      final game = QuizGame(questions);
      for (var i = 0; i < questions.length; i++) {
        game.answer(correct: i < 6, elapsed: Duration.zero); // 6 of 8 = 75 %
        game.next();
      }
      expect(game.isFinished, isTrue);
      expect(game.goalReached, isTrue);
      expect(game.stars, 2);

      final weak = QuizGame(questions);
      for (var i = 0; i < questions.length; i++) {
        weak.answer(correct: i < 5, elapsed: Duration.zero); // 5 of 8 = 62 %
        weak.next();
      }
      expect(weak.goalReached, isFalse);
      expect(weak.stars, 1);
    });
  });

  group('screens', () {
    const profile = '{"name":"Elif","avatar":"🐨","grade":"vs2"}';

    Future<TestApp> open(WidgetTester tester) async {
      final app = await TestApp.start(
        tester,
        prefs: {'language': 'en', 'profile': profile, 'subject': 'religion'},
        // 8 September 2026: Schulwoche 1.
        clock: () => DateTime(2026, 9, 8, 9),
      );
      await app.pump(tester);
      return app;
    }

    testWidgets('home shows only this week; the Wochenplan has four steps', (tester) async {
      final app = await open(tester);
      expect(find.byKey(const Key('thisWeekHero')), findsOneWidget);
      expect(find.text('Ich bin ich – und wir sind eine Klasse'), findsOneWidget);
      expect(find.byKey(const Key('storiesButton')), findsNothing);

      await tester.tap(find.byKey(const Key('thisWeekHero')));
      await tester.pumpAndSettle();
      for (final p in WeekPhase.values) {
        expect(find.byKey(Key('phase_${p.name}')), findsOneWidget);
      }

      // Learn: card by card, each can be read aloud, then it counts as done.
      await tester.tap(find.byKey(const Key('phase_learn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('speakCard')).first);
      await tester.pump();
      expect(app.speech.spoken.last, startsWith('Im Religionsunterricht'));
      for (var i = 0; i < 20 && find.byKey(const Key('learnNext')).evaluate().isNotEmpty; i++) {
        await tester.tap(find.byKey(const Key('learnNext')));
        await tester.pumpAndSettle();
      }
      expect(find.byKey(const Key('phase_learn')), findsOneWidget);
      final learn = await tester.runAsync(
        () => app.services.progress.get(ProgressType.weekPhase, 'religion-islam-vs2-w01:learn'),
      );
      expect(learn?.completed, isTrue);

      // Self-check: rate every goal; "not yet" means the goal is not reached.
      await tester.tap(find.byKey(const Key('phase_check')));
      await tester.pumpAndSettle();
      for (var i = 0; i < 3; i++) {
        await tester.ensureVisible(find.byKey(Key('rate_${i}_yes')));
        await tester.tap(find.byKey(Key('rate_${i}_yes')));
        await tester.pump();
      }
      await tester.ensureVisible(find.byKey(const Key('selfCheckDone')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('selfCheckDone')));
      await tester.pumpAndSettle();
      // Let the database write (real async) finish.
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.text('⭐⭐⭐'), findsOneWidget, reason: 'self-check shows as done');
      final check = await tester.runAsync(
        () => app.services.progress.get(ProgressType.weekPhase, 'religion-islam-vs2-w01:check'),
      );
      expect(check?.stars, 3);
    });

    testWidgets('quiz game: answer, feedback with points, result "goal reached"', (tester) async {
      final app = await open(tester);
      final week = bundledWeek(1);
      QuizGame? result;
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      nav
          .push(
            MaterialPageRoute<QuizGame>(
              builder: (_) => QuizGameScreen(week: week, random: Random(3)),
            ),
          )
          .then((g) => result = g);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('quizStart')));
      await tester.pump(const Duration(milliseconds: 400));

      final questions = QuizBuilder.build(week, random: Random(3));
      for (final q in questions) {
        final right = switch (q) {
          MultipleChoiceExercise(:final options, :final correct) => options[correct].de,
          TrueFalseExercise(:final correct) => correct ? 'True' : 'False',
          _ => '',
        };
        await tester.tap(find.text(right).last);
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.textContaining('Correct!'), findsOneWidget);
        await tester.tap(find.byKey(const Key('quizNext')));
        await tester.pump(const Duration(milliseconds: 400));
      }
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Goal reached!'), findsOneWidget);
      expect(app.audio.played, contains(SoundEffect.reward));
      await tester.tap(find.byKey(const Key('quizDone')));
      await tester.pumpAndSettle();
      expect(result?.stars, 3);
      expect(result?.points, greaterThan(8 * 900));
    });
  });
}
