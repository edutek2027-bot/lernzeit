import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/data/progress_repository.dart';
import 'package:lernzeit/models/letters.dart';
import 'package:lernzeit/models/lernstand.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

LetterCourse course() => LetterCourse.fromJson(
  (jsonDecode(File('assets/content/letters/de-vs1.json').readAsStringSync()) as Map).cast(),
);

ProgressEntry entry(ProgressType t, String id, int stars) =>
    ProgressEntry(type: t, itemId: id, stars: stars, attempts: 1, completedAt: DateTime(2026));

void main() {
  test('status: grey, yellow, green; summary for parents and the teacher', () {
    final c = course();
    final a = c.letters.first;
    final m = c.letters.firstWhere((u) => u.id == 'm');
    final results = {
      for (final s in c.stationsOf(a))
        s.progressId(a): entry(ProgressType.letterStation, s.progressId(a), 3),
      'm:meet': entry(ProgressType.letterStation, 'm:meet', 2),
    };
    final ratings = {
      for (final s in c.stationsOf(a))
        s.progressId(a): entry(ProgressType.letterSelfCheck, s.progressId(a), 3),
      'm:meet': entry(ProgressType.letterSelfCheck, 'm:meet', 2),
    };
    final ls = Lernstand(c, results, ratings);
    expect(ls.status(a), LetterStatus.done);
    expect(ls.status(m), LetterStatus.practising);
    expect(ls.status(c.letters.last), LetterStatus.notStarted);
    expect(ls.doneCount, 1);
    final mc = ls.competences(m);
    expect(mc.map((x) => x.station), c.stationsOf(m));
    expect(mc.first.stars, 2);
    expect(mc.first.rating, SelfRating.almost);
    expect(mc[1].practised, isFalse);

    final text = ls.summary(
      title: 'Lernstand',
      doneLabel: 'geschafft',
      practisingLabel: 'in Arbeit',
      selfLabel: 'Selbst',
    );
    expect(text, contains('✅ geschafft: A'));
    expect(text, contains('🔸 in Arbeit: M'));
    expect(text, contains('A 😊😊😊😊'));
    expect(text, contains('M 😐······'));
  });

  test('a self-rating can go down and is not counted as stars', () async {
    final (db, _) = await openTestDatabase();
    final progress = ProgressRepository(db);
    await progress.recordCompletion(ProgressType.letterStation, 'm:meet', stars: 2);
    await progress.recordRating(ProgressType.letterSelfCheck, 'm:meet', 3);
    await progress.recordRating(ProgressType.letterSelfCheck, 'm:meet', 1);
    final r = await progress.all(ProgressType.letterSelfCheck);
    expect(r['m:meet']?.stars, 1, reason: 'the newest rating counts');
    expect(await progress.totalStars(), 2, reason: 'only the station stars');
  });

  testWidgets('Lernstandsheft: listen to a sentence, rate it, see the tile', (tester) async {
    final app = await TestApp.start(
      tester,
      prefs: {
        'language': 'de',
        'profile': '{"name":"Uli","avatar":"🦊","grade":"vs1"}',
        'subject': 'german',
      },
    );
    await tester.runAsync(
      () => app.services.progress.recordCompletion(ProgressType.letterStation, 'a:meet', stars: 3),
    );
    await app.pump(tester);
    await tester.tap(find.byKey(const Key('letterJourneyButton')));
    await tester.pumpAndSettle();
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    await settle();
    await tester.tap(find.byKey(const Key('lernstandButton')));
    await settle();
    expect(find.text('0 von 39 Buchstaben geschafft!'), findsOneWidget);

    await tester.tap(find.byKey(const Key('lernstand_a')));
    await settle();
    expect(find.text('Ich kenne den Buchstaben A.'), findsOneWidget);
    expect(find.text('In der App: ⭐⭐⭐'), findsOneWidget);
    await tester.tap(find.byKey(const Key('competenceListen_meet')));
    await tester.pump();
    expect(app.speech.spoken.last, 'Ich kenne den Buchstaben A.');

    await tester.tap(find.byKey(const Key('rate_meet_3')));
    await settle();
    expect(app.speech.spoken, contains('Kann ich!'));
    final ratings = (await tester.runAsync(
      () => app.services.progress.all(ProgressType.letterSelfCheck),
    ))!;
    expect(ratings['a:meet']?.stars, 3);

    // Share the summary for parents and the teacher.
    await tester.tap(find.byType(BackButton));
    await settle();
    await tester.tap(find.byKey(const Key('lernstandShare')));
    await settle();
    expect(app.sharing.shared.single, contains('🔸 in Arbeit: A'));
    expect(app.sharing.shared.single, contains('(Uli)'));
  });
}
