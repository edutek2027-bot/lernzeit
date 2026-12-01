import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/data/progress_repository.dart';
import 'package:lernzeit/models/curriculum.dart';
import 'package:lernzeit/models/exercise_session.dart';
import 'package:material_ui/material_ui.dart';

import 'curriculum_model_test.dart' show weekJson;
import 'helpers.dart';

void main() {
  final week = WeekTopic.fromJson(weekJson());
  final matching = week.exercises.whereType<MatchingExercise>().single;

  group('ExerciseSession', () {
    test('only the first answer counts; stars and mistakes at the end', () {
      final s = ExerciseSession(week.exercises);
      expect(s.total, 3);
      s.answer(false);
      s.answer(true); // ignored: the first answer counts
      expect(s.resultOf(week.exercises[0]), isFalse);
      expect(s.next(), isTrue);
      s.answer(true);
      s.next();
      s.answer(true);
      expect(s.isLast, isTrue);
      expect(s.next(), isFalse);
      expect(s.isFinished, isTrue);
      expect(s.correctCount, 2);
      expect(s.stars, 1, reason: '2 of 3 = 67 % → 1 star');
      expect(s.mistakes.single.id, week.exercises[0].id);
    });

    test('all right gives three stars', () {
      final s = ExerciseSession(week.exercises);
      for (var i = 0; i < s.total; i++) {
        s.answer(true);
        s.next();
      }
      expect(s.stars, 3);
      expect(s.mistakes, isEmpty);
    });

    test('multiple-choice options are shown in a shuffled, stable order', () {
      final mc = week.exercises.whereType<MultipleChoiceExercise>().first;
      final positions = <int>{};
      for (var seed = 0; seed < 30; seed++) {
        final s = ExerciseSession(week.exercises, random: Random(seed));
        final order = s.optionOrder(mc);
        expect(order.toSet(), {for (var i = 0; i < mc.options.length; i++) i});
        expect(s.optionOrder(mc), same(order), reason: 'stable within a session');
        positions.add(order.indexOf(mc.correct));
      }
      expect(positions.length, greaterThan(1), reason: 'the right answer moves around');
    });
  });

  group('MatchingState', () {
    test('right side is shuffled; pairs match, wrong taps count as mistakes', () {
      for (var seed = 0; seed < 20; seed++) {
        final m = MatchingState(matching, random: Random(seed));
        expect(m.rightOrder, isNot(orderedEquals([0, 1])), reason: 'never in solution order');
      }
      final m = MatchingState(matching, random: Random(1));
      int slotOf(int pair) => m.rightOrder.indexOf(pair);
      expect(m.tapRight(0), MatchResult.ignored, reason: 'pick a left item first');
      expect(m.tapLeft(0), MatchResult.selected);
      expect(m.tapRight(slotOf(1)), MatchResult.wrong);
      expect(m.mistakes, 1);
      m.tapLeft(0);
      expect(m.tapRight(slotOf(0)), MatchResult.matched);
      expect(m.tapLeft(0), MatchResult.ignored, reason: 'already matched');
      m.tapLeft(1);
      expect(m.tapRight(slotOf(1)), MatchResult.matched);
      expect(m.isComplete, isTrue);
      expect(m.solvedWithoutMistakes, isFalse);
    });
  });

  group('screens', () {
    const prefs = <String, Object>{
      'language': 'de',
      'profile': '{"name":"Elif","avatar":"🐨","grade":"vs2"}',
    };

    Future<TestApp> openWeek(WidgetTester tester, int week) async {
      final app = await TestApp.start(tester, prefs: prefs, clock: () => DateTime(2026, 12, 1));
      await app.pump(tester);
      await tester.tap(find.byKey(const Key('schoolButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('course_religion-islam-vs2-2026-27')));
      await tester.pumpAndSettle();
      final tile = find.byKey(Key('week_$week'));
      await tester.scrollUntilVisible(tile, 200, scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await tester.pumpAndSettle();
      return app;
    }

    Future<void> tapVisible(WidgetTester tester, Finder f) async {
      await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    testWidgets('week 12: all exercises right → three stars, saved', (tester) async {
      final app = await openWeek(tester, 12);
      await tapVisible(tester, find.byKey(const Key('startExercises')));
      expect(find.text('Übung 1 von 2'), findsOneWidget);

      await tester.tap(find.byKey(const Key('option_0'))); // ein Schiff
      await tester.pumpAndSettle();
      expect(find.textContaining('Super gemacht!'), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('exerciseNext')));

      await tester.tap(find.byKey(const Key('answerFalse')));
      await tester.pumpAndSettle();
      expect(
        find.text('Nuh war viele Jahre lang geduldig.'),
        findsOneWidget,
        reason: 'explanation',
      );
      await tapVisible(tester, find.byKey(const Key('exerciseNext')));

      expect(find.byKey(const Key('exerciseResult')), findsOneWidget);
      expect(find.text('2 von 2 richtig'), findsOneWidget);
      expect(find.byKey(const Key('retryMistakes')), findsNothing);
      final entry = await tester.runAsync(
        () => app.services.progress.get(ProgressType.weekExercises, 'religion-islam-vs2-w12'),
      );
      expect(entry?.stars, 3);
      expect(app.audio.played.length, greaterThanOrEqualTo(3));
    });

    testWidgets('week 2: mistakes, matching, then practising only the mistakes', (tester) async {
      await openWeek(tester, 2);
      await tapVisible(tester, find.byKey(const Key('startExercises')));

      await tester.tap(find.byKey(const Key('option_1'))); // wrong
      await tester.pumpAndSettle();
      expect(find.textContaining('Die Antwort ist: Allah'), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('exerciseNext')));

      await tester.tap(find.byKey(const Key('answerTrue'))); // right
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const Key('exerciseNext')));

      // Matching: read the shuffled right side to find each partner.
      const solution = {'☀️': 'die Sonne', '🌙': 'der Mond', '🌳': 'der Baum', '🐟': 'der Fisch'};
      String label(String key) => tester
          .widgetList<Text>(find.descendant(of: find.byKey(Key(key)), matching: find.byType(Text)))
          .first
          .data!;
      int slotFor(String right) =>
          List.generate(4, (i) => i).firstWhere((i) => label('right_$i') == right);
      // One deliberate wrong pairing first.
      await tester.tap(find.byKey(const Key('left_0')));
      await tester.pump();
      await tester.tap(find.byKey(Key('right_${slotFor('der Mond')}')));
      await tester.pump();
      expect(find.byKey(const Key('matchingWrong')), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.byKey(Key('left_$i')));
        await tester.pump();
        await tester.tap(find.byKey(Key('right_${slotFor(solution[label('left_$i')]!)}')));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('exerciseFeedback')), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('exerciseNext')));

      expect(find.text('1 von 3 richtig'), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('retryMistakes')));
      expect(find.text('Übung 1 von 2'), findsOneWidget, reason: 'only the two mistakes');
    });

    testWidgets('a Short that cannot load shows a message; the week still works', (tester) async {
      await openWeek(tester, 3);
      await tapVisible(tester, find.byKey(const Key('short_bismillah-short')));
      expect(find.byKey(const Key('shortUnavailable')), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      // Back on the week: everything else is still there and usable.
      expect(find.byKey(const Key('short_bismillah-short')), findsOneWidget);
      expect(find.byKey(const Key('startExercises')), findsOneWidget);
    });
  });
}
