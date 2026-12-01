import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/data/progress_repository.dart';
import 'package:lernzeit/models/curriculum.dart';
import 'package:lernzeit/models/school_grade.dart';
import 'package:lernzeit/models/story.dart';
import 'package:lernzeit/models/word_pack.dart';
import 'package:lernzeit/screens/curriculum/week_topic_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  const profileNoGrade = '{"name":"Elif","avatar":"🐨"}';
  const profileVs2 = '{"name":"Elif","avatar":"🐨","grade":"vs2"}';

  Future<TestApp> open(
    WidgetTester tester, {
    required String profile,
    DateTime? today,
    String language = 'de',
  }) async {
    final app = await TestApp.start(
      tester,
      prefs: {'language': language, 'profile': profile},
      clock: () => today ?? DateTime(2026, 12, 1, 9),
    );
    await app.pump(tester);
    await tester.tap(find.byKey(const Key('schoolButton')));
    await tester.pumpAndSettle();
    return app;
  }

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
  }

  testWidgets('choose a grade, open the course and this week\'s topic', (tester) async {
    final app = await open(tester, profile: profileNoGrade);
    expect(find.text('In welche Klasse gehst du?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('grade_vs2')));
    await tester.pumpAndSettle();
    expect(app.state.profile?.grade, SchoolGrade.vs2);

    await tester.tap(find.byKey(const Key('course_religion-islam-vs2-2026-27')));
    await tester.pumpAndSettle();
    // 1 December 2026 is school week 12 (Herbstferien week not counted).
    expect(find.text('Diese Woche · 12. Schulwoche'), findsOneWidget);
    expect(find.text('Der Prophet Nuh und die Arche'), findsWidgets);

    await tester.tap(find.byKey(const Key('thisWeekCard')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('weekTitle')), findsOneWidget);
    expect(find.textContaining('Das lerne ich diese Woche'), findsOneWidget);

    // A concept opens, is read aloud and counts as done.
    final concept = find.byKey(const Key('material_begriff-sabr'));
    await scrollTo(tester, concept);
    await tester.tap(concept);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('conceptExplanation_begriff-sabr')), findsOneWidget);
    expect(app.speech.spoken.last, startsWith('die Geduld (Sabr).'));
    final entry = await tester.runAsync(
      () => app.services.progress.get(ProgressType.material, 'religion-islam-vs2-w12:begriff-sabr'),
    );
    expect(entry?.completed, isTrue);
    expect(entry?.stars, 0, reason: 'materials do not inflate the star count');

    // Turkish translation on demand (finders scoped to the week screen; the
    // course screen below has the same language chips).
    Finder inWeek(Finder f) => find.descendant(of: find.byType(WeekTopicScreen), matching: f);
    final weekList = inWeek(find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(
      inWeek(find.byKey(const Key('weekTitle'))),
      -300,
      scrollable: weekList,
    );
    await tester.tap(inWeek(find.byKey(const Key('curriculumLang_tr'))));
    await tester.pumpAndSettle();
    expect(app.state.curriculumLanguage, 'tr');
    expect(inWeek(find.text('Hz. Nuh ve gemisi')), findsOneWidget);
  });

  testWidgets('reading text opens in the player without autoplay', (tester) async {
    final app = await open(tester, profile: profileVs2);
    await tester.tap(find.byKey(const Key('course_religion-islam-vs2-2026-27')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('thisWeekCard')));
    await tester.pumpAndSettle();
    final text = find.byKey(const Key('material_lesetext'));
    await scrollTo(tester, text);
    await tester.tap(text);
    await tester.pumpAndSettle();
    expect(find.text('Nuh baut ein Schiff'), findsOneWidget);
    expect(app.speech.spoken, isEmpty, reason: 'the child starts reading aloud');
    await tester.tap(find.byKey(const Key('playPause')));
    await tester.pumpAndSettle();
    expect(app.speech.spoken.first, startsWith('Prophet Nuh lud die Menschen'));
  });

  testWidgets('during the holidays this week shows the break', (tester) async {
    await open(tester, profile: profileVs2, today: DateTime(2026, 10, 28));
    await tester.tap(find.byKey(const Key('course_religion-islam-vs2-2026-27')));
    await tester.pumpAndSettle();
    expect(find.text('Jetzt sind Ferien: Herbstferien'), findsOneWidget);
  });

  testWidgets('topics can be searched and grouped by curriculum area', (tester) async {
    await open(tester, profile: profileVs2);
    await tester.tap(find.byKey(const Key('course_religion-islam-vs2-2026-27')));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('topicSearch')));
    await tester.enterText(find.byKey(const Key('topicSearch')), 'bismillah');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('week_3')), findsOneWidget);
    expect(find.byKey(const Key('week_1')), findsNothing);

    await tester.enterText(find.byKey(const Key('topicSearch')), '');
    await tester.tap(find.text('Nach Thema'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Glaube an Allah'));
    expect(find.text('Glaube an Allah'), findsOneWidget);
  });

  test('bundled sample course and weeks are valid and their links resolve', () {
    Object? read(String path) => jsonDecode(File('assets/content/$path').readAsStringSync());
    final manifest = read('manifest.json') as Map;
    final storyIds = {for (final e in manifest['stories'] as List) e['id']};
    final packIds = {for (final e in manifest['wordPacks'] as List) e['id']};
    final courses = [for (final e in manifest['courses'] as List) Course.fromJson(read(e['url']))];
    final courseIds = {for (final c in courses) c.id};
    for (final e in manifest['weeks'] as List) {
      final w = WeekTopic.fromJson(read(e['url']));
      expect(w.id, e['id']);
      expect(courseIds, contains(w.courseId));
      for (final m in w.materials) {
        if (m is StoryLink) expect(storyIds, contains(m.storyId), reason: '${w.id}/${m.id}');
        if (m is MemoryLink) expect(packIds, contains(m.packId), reason: '${w.id}/${m.id}');
        if (m is ReadingText) {
          // Readable as a story for the player.
          final s = WeekTopicScreen.readingAsStory(w, m, 'de');
          expect(Story.fromJson(s.toJson()).segments, hasLength(m.paragraphs.length));
        }
      }
      expect(w.exercises, isNotEmpty, reason: '${w.id} has Übungen for step 3');
    }
    expect(
      courses.map((c) => c.grade).toSet(),
      SchoolGrade.values.toSet(),
      reason: 'one course per grade',
    );
    for (final c in courses) {
      expect(c.calendar.schoolWeekOn(DateTime(2026, 12, 1)), 12, reason: c.id);
    }
    expect(wordLanguages, contains('de'));
  });
}
