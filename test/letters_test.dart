import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/data/progress_repository.dart';
import 'package:lernzeit/models/letters.dart';
import 'package:lernzeit/screens/letters/letter_screens.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

LetterCourse course() => LetterCourse.fromJson(
  (jsonDecode(File('assets/content/letters/de-vs1.json').readAsStringSync()) as Map).cast(),
);

void main() {
  group('letter course', () {
    test('order as in a typical Fibel: Dauerlaute and vowels first, then S–F', () {
      expect(course().letters.map((u) => u.upper), [
        'M', 'A', 'I', 'O', 'L', 'U', // Phase 1
        'S', 'E', 'N', 'R', 'T', 'F', // Phase 2
        'W', 'H', 'Ei', 'D', 'K', 'Au', // Phase 3
      ]);
    });

    test('a detective word has the sound only once (no doubt where it is)', () {
      for (final u in course().letters) {
        for (final d in u.detective) {
          // Double letters (Lamm, Bett) count as one sound.
          final w = d.word.toLowerCase().replaceAllMapped(RegExp(r'(.)\1'), (m) => m[1]!);
          final g = u.lower;
          expect(g.allMatches(w).length, 1, reason: '${u.upper}: ${d.word}');
        }
      }
    });

    test('first sentences from letter T on', () {
      final t = course().letters.firstWhere((u) => u.id == 't');
      expect(t.words.map((w) => w.text), contains('Uli malt.'));
      expect(t.words.firstWhere((w) => w.text == 'Uli malt.').syllables, ['U', 'li', ' malt.']);
    });

    test('words and syllables use only letters learned so far', () {
      final c = course();
      for (final u in c.letters) {
        for (final w in u.words) {
          expect(c.readable(w.syllableText, u), isTrue, reason: '${u.upper}: ${w.text}');
        }
        for (final s in u.syllables) {
          expect(c.readable(s, u), isTrue, reason: '${u.upper}: $s');
        }
      }
      expect(c.readable('Uli', c.letters[4]), isFalse, reason: 'U comes after L');
      expect(c.readable('Uli', c.letters[5]), isTrue);
      // Diphthongs only after their island, not as single letters.
      final w = c.letters.firstWhere((u) => u.id == 'w');
      final ei = c.letters.firstWhere((u) => u.id == 'ei');
      expect(c.readable('Eis', w), isFalse);
      expect(c.readable('Eis', ei), isTrue);
      expect(c.readable('Mu-se-um', c.letters.firstWhere((u) => u.id == 'e')), isTrue);
      expect(c.readable('Stern', c.letters.last), isFalse, reason: 'St comes in phase 5');
    });

    test('Hör-Detektiv: the sound really is at the given position', () {
      for (final u in course().letters) {
        final g = u.lower.toLowerCase();
        expect(u.detective.length, greaterThanOrEqualTo(3));
        for (final d in u.detective) {
          final w = d.word.toLowerCase();
          final ok = switch (d.position) {
            SoundPosition.start => w.startsWith(g),
            SoundPosition.end => w.endsWith(g),
            SoundPosition.middle => w.substring(1, w.length - 1).contains(g),
          };
          expect(ok, isTrue, reason: '${u.upper}: ${d.word} ${d.position.name}');
        }
      }
    });

    test('every letter has an anchor picture and facts to get to know it', () {
      for (final u in course().letters) {
        expect(u.anchor.emoji, isNotNull);
        expect(u.facts.length, greaterThanOrEqualTo(3), reason: u.upper);
        expect(u.anchor.text.toLowerCase(), startsWith(u.lower));
      }
      final uhu = course().letters.firstWhere((u) => u.id == 'u');
      expect(uhu.anchor.text, 'Uhu');
      expect(uhu.words.map((w) => w.text), contains('Uli'));
    });

    test('the catch board has 5 targets and no look-alikes (I and l)', () {
      final c = course();
      for (final u in c.letters) {
        for (var seed = 0; seed < 20; seed++) {
          final board = LetterBoard.build(u, Random(seed));
          expect(board, hasLength(LetterBoard.size));
          expect(board.where((s) => LetterBoard.isTarget(u, s)), hasLength(LetterBoard.targets));
          final wrong = board.where((s) => !LetterBoard.isTarget(u, s));
          expect(wrong, isNot(contains('I')));
          expect(wrong, isNot(contains('l')));
        }
      }
    });

    test('for Ei the look-alike groups (ie, eu, au) are among the wrong answers', () {
      final ei = course().letters.firstWhere((u) => u.id == 'ei');
      final board = LetterBoard.build(ei, Random(2));
      expect(board, hasLength(LetterBoard.size));
      expect(board.where((s) => LetterBoard.isTarget(ei, s)), hasLength(LetterBoard.targets));
      expect(
        board.where((s) => const ['Ie', 'ie', 'Eu', 'eu', 'Au', 'au'].contains(s)),
        hasLength(4),
      );
    });

    test('the first letter has no syllables or words yet, later ones all stations', () {
      final c = course();
      expect(c.letters.first.stations, [
        LetterStation.meet,
        LetterStation.listen,
        LetterStation.find,
      ]);
      expect(c.letters.last.stations, LetterStation.values);
    });
  });

  testWidgets('letter U: Uhu, all five stations, letter done', (tester) async {
    final app = await TestApp.start(
      tester,
      prefs: {
        'language': 'de',
        'profile': '{"name":"Uli","avatar":"🦊","grade":"vs1"}',
        'subject': 'german',
      },
    );
    await app.pump(tester);
    await tester.tap(find.byKey(const Key('letterJourneyButton')));
    await tester.pumpAndSettle();
    final u = find.byKey(const Key('letter_u'));
    await tester.scrollUntilVisible(u, 300, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(u);
    await tester.pumpAndSettle();

    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    Future<void> openStation(LetterStation s) async {
      final f = find.byKey(Key('station_${s.name}'));
      await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    Future<void> next() async {
      await tester.tap(find.byKey(const Key('roundNext')));
      await tester.pumpAndSettle();
    }

    // 1. Kennenlernen: "U wie Uhu", the facts, the letter.
    await openStation(LetterStation.meet);
    expect(app.speech.spoken.last, 'U wie Uhu');
    expect(find.text('🦉'), findsWidgets);
    await tester.tap(find.byKey(const Key('meetNext')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('fact_0')), findsOneWidget);
    expect(app.speech.spoken.last, startsWith('Der Uhu ist eine große Eule'));
    while (find.byKey(const Key('bigLetter')).evaluate().isEmpty) {
      await tester.tap(find.byKey(const Key('meetNext')));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const Key('meetNext')));
    await settle();

    // 2. Hör-Detektiv: the word is spoken, the child picks the position.
    await openStation(LetterStation.listen);
    final unit = course().letters.firstWhere((u) => u.id == 'u');
    for (var i = 0; i < unit.detective.length; i++) {
      final word = app.speech.spoken.last;
      final d = unit.detective.firstWhere((d) => d.word == word);
      await tester.tap(find.byKey(Key('pos_${d.position.name}')));
      await tester.pumpAndSettle();
      await next();
    }
    await settle();

    // 3. Buchstaben fangen: one wrong tap, then all U and u.
    await openStation(LetterStation.find);
    final bubbles = List.generate(12, (i) => find.byKey(Key('bubble_$i')));
    String label(Finder b) =>
        tester.widget<Text>(find.descendant(of: b, matching: find.byType(Text))).data!;
    final wrong = bubbles.firstWhere((b) => !['U', 'u'].contains(label(b)));
    await tester.tap(wrong);
    await tester.pumpAndSettle();
    for (final b in bubbles.where((b) => ['U', 'u'].contains(label(b))).toList()) {
      await tester.tap(b);
      await tester.pump(const Duration(milliseconds: 300));
    }
    await tester.pump(const Duration(seconds: 1));
    await settle();

    // 4. Silben-Schaukel: join, then pick the heard syllable.
    await openStation(LetterStation.syllables);
    for (var i = 0; i < unit.syllables.length; i++) {
      await tester.tap(find.byKey(const Key('syllableJoin')));
      await tester.pumpAndSettle();
      await next();
    }
    for (var i = 0; i < unit.syllables.length; i++) {
      await tester.tap(find.byKey(Key('syllableOption_${app.speech.spoken.last}')));
      await tester.pumpAndSettle();
      await next();
    }
    await settle();

    // 5. Lesen & Hören: picture words and names (Uli) with self-check.
    await openStation(LetterStation.read);
    for (var i = 0; i < unit.words.length; i++) {
      final w = tester.widget<SyllableWord>(find.byKey(const Key('readWord'))).word;
      if (w.emoji != null) {
        await tester.tap(find.byKey(Key('pic_${w.emoji}')));
      } else {
        await tester.tap(find.byKey(const Key('readListen')));
        await tester.pumpAndSettle();
        expect(app.speech.spoken.last, w.text);
        await tester.tap(find.byKey(const Key('readRight')));
      }
      await tester.pumpAndSettle();
      await next();
    }
    await settle();

    final stars = await tester.runAsync(
      () => app.services.progress.all(ProgressType.letterStation),
    );
    expect(stars!['u:meet']?.stars, 3);
    expect(stars['u:find']?.stars, 2, reason: 'one wrong tap');
    expect(stars['u:read']?.stars, 3);
    expect(stars.keys.where((k) => k.startsWith('u:')), hasLength(5));
    await tester.scrollUntilVisible(
      find.byKey(const Key('letterDone')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('🏆 Buchstabe geschafft!'), findsOneWidget);
  });
}
