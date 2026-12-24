import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/data/progress_repository.dart';
import 'package:lernzeit/models/letters.dart';
import 'package:lernzeit/models/strokes.dart';
import 'package:lernzeit/screens/letters/letter_screens.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

LetterCourse course() => LetterCourse.fromJson(
  (jsonDecode(File('assets/content/letters/de-vs1.json').readAsStringSync()) as Map).cast(),
);

void main() {
  group('letter course', () {
    test('order: vowels first, then Dauerlaute, then Stopplaute', () {
      expect(course().letters.map((u) => u.upper), [
        'A', 'E', 'I', 'O', 'U', 'M', 'L', // Phase 1
        'S', 'N', 'R', 'T', 'F', // Phase 2
        'W', 'H', 'Ei', 'D', 'K', 'Au', // Phase 3
        'Sch', 'G', 'Z', 'Ie', 'B', 'Ch', // Phase 4
        'P', 'Eu', 'J', 'Ä', 'Ö', 'Ü', 'St', 'Sp', 'Pf', 'V', 'ß', 'Qu', 'X', 'Y', 'C', // Phase 5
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
      LetterUnit at(String id) => c.letters.firstWhere((u) => u.id == id);
      expect(c.readable('Uli', at('m')), isFalse, reason: 'L comes after M');
      expect(c.readable('Uli', at('l')), isTrue);
      // The word bank is filtered the same way.
      for (final u in c.letters) {
        final p = c.practiceWords(u);
        for (final w in [...p.fresh, ...p.repeat]) {
          expect(c.readable(w.syllableText, u), isTrue, reason: '${u.upper}: ${w.text}');
        }
      }
      // Diphthongs only after their island, not as single letters.
      final w = c.letters.firstWhere((u) => u.id == 'w');
      final ei = c.letters.firstWhere((u) => u.id == 'ei');
      expect(c.readable('Eis', w), isFalse);
      expect(c.readable('Eis', ei), isTrue);
      expect(c.readable('Mu-se-um', at('s')), isTrue);
      expect(c.readable('Stern', at('ue')), isFalse, reason: 'St has its own island');
      expect(c.readable('Stern', at('st')), isTrue);
      expect(c.readable('Nest', at('t')), isTrue, reason: 'st inside a syllable is s + t');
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
        // Ie, Ch and ß never start a word (Biene, Drache, Fuß); for Ä, Ö, Ü,
        // X and Y a well-known animal or thing is better (Känguru, Löwe, Taxi).
        final anchor = u.anchor.text.toLowerCase();
        const inside = {'ie', 'ch', 'ä', 'ö', 'ü', 'ß', 'x', 'y'};
        expect(
          inside.contains(u.lower) ? anchor.contains(u.lower) : anchor.startsWith(u.lower),
          isTrue,
          reason: u.anchor.text,
        );
      }
      final uhu = course().letters.firstWhere((u) => u.id == 'u');
      expect(uhu.anchor.text, 'Uhu');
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

    test('phase 4: groups are read as one sound', () {
      final c = course();
      LetterUnit at(String id) => c.letters.firstWhere((u) => u.id == id);
      expect(c.readable('Schu-le', at('sch')), isTrue);
      expect(c.readable('Buch', at('sch')), isFalse, reason: 'B and Ch come later');
      expect(c.readable('Bie-ne', at('ie')), isFalse, reason: 'B comes after Ie');
      expect(c.readable('Ku-chen', at('b')), isFalse, reason: 'Ch is the last island');
      expect(c.readable('Ku-chen', at('ch')), isTrue);
      // "Schule" has no ch sound; ch never starts a syllable (ach, ich …).
      final ch = at('ch');
      final p = c.practiceWords(ch);
      expect(p.fresh.map((w) => w.text), isNot(contains('Schule')));
      expect(c.syllableCarpet(ch), ['ach', 'ech', 'ich', 'och', 'uch']);
      expect(c.readWords(ch).map((w) => w.text), isNot(contains('Fisch')));
      expect(at('ie').spoken, 'langes I');
      expect(at('b').spoken, 'B');
      // b/d/p are the classic mix-up: they are on the B board.
      final board = LetterBoard.build(at('b'), Random(1));
      expect(board.where((s) => const ['d', 'p', 'q', 'D', 'P'].contains(s)), hasLength(4));
      expect(board.where((s) => LetterBoard.isTarget(at('b'), s)), hasLength(LetterBoard.targets));
    });

    test('phase 5: St/Sp only at the start of a syllable, ß shown once', () {
      final c = course();
      LetterUnit at(String id) => c.letters.firstWhere((u) => u.id == id);
      final st = c.practiceWords(at('st')).fresh.map((w) => w.text);
      expect(st, containsAll(['Stern', 'Stuhl', 'gestern']));
      expect(st, isNot(contains('Nest')));
      final carpet = c.syllableCarpet(at('st'));
      expect(carpet.take(5), ['Sta', 'Ste', 'Sti', 'Sto', 'Stu']);
      expect(carpet.where((s) => s.endsWith('st')), isEmpty, reason: 'ast is no scht');
      expect(c.syllableCarpet(at('ss')), ['aß', 'eß', 'iß', 'oß', 'uß', 'äß', 'öß', 'üß']);
      expect(at('ss').label, 'ß');
      expect(at('p').label, 'P p');
      expect(at('qu').spoken, 'kw');
      expect(c.readable('Qual-le', at('v')), isFalse, reason: 'Qu comes after V');
      expect(c.readable('Zu-cker', at('y')), isFalse, reason: 'ck needs the C');
      expect(c.readable('Zu-cker', at('c')), isTrue);
      final board = LetterBoard.build(at('ae'), Random(3));
      expect(board.where((s) => const ['a', 'ö', 'ü', 'A'].contains(s)), hasLength(4));
    });

    test('vowels: get to know, listen, find, trace; from M on all stations', () {
      final c = course();
      for (final v in c.letters.take(5)) {
        expect(c.stationsOf(v), [
          LetterStation.meet,
          LetterStation.listen,
          LetterStation.find,
          LetterStation.trace,
        ]);
      }
      for (final u in c.letters.skip(5)) {
        expect(c.stationsOf(u), LetterStation.values, reason: u.upper);
      }
    });

    test('M: a Silbenteppich and many words to read (also at home)', () {
      final c = course();
      final m = c.letters.firstWhere((u) => u.id == 'm');
      expect(c.syllableCarpet(m), ['Ma', 'Me', 'Mi', 'Mo', 'Mu', 'am', 'em', 'im', 'om', 'um']);
      final words = c.practiceWords(m).fresh.map((w) => w.text);
      expect(words, containsAll(['Mama', 'Oma', 'Omi', 'Mimi', 'Mia', 'Emma']));
      // Opa and Uhu come with P and H.
      expect(words, isNot(contains('Opa')));
      final h = c.letters.firstWhere((u) => u.id == 'h');
      expect(c.practiceWords(h).fresh.map((w) => w.text), contains('Uhu'));
      expect(c.syllableCarpet(h), isNot(contains('ah')), reason: 'silent h');
    });

    test('every consonant island has many words; the list grows', () {
      final c = course();
      var before = 0;
      for (final u in c.letters.skip(5)) {
        final p = c.practiceWords(u);
        expect(p.fresh.length, greaterThanOrEqualTo(6), reason: u.upper);
        final all = p.fresh.length + p.repeat.length;
        expect(all, greaterThan(before), reason: u.upper);
        before = all;
        expect(c.readWords(u).length, greaterThanOrEqualTo(4), reason: u.upper);
      }
      expect(before, greaterThan(120), reason: 'by the end most of the word bank is readable');
    });
  });

  testWidgets('letter M: Maus, all stations, reading list for home, letter done', (
    tester,
  ) async {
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
    final u = find.byKey(const Key('letter_m'));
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

    // 1. Kennenlernen: "M wie Maus", the facts, the letter.
    await openStation(LetterStation.meet);
    expect(app.speech.spoken.last, 'M wie Maus');
    expect(find.text('🐭'), findsWidgets);
    await tester.tap(find.byKey(const Key('meetNext')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('fact_0')), findsOneWidget);
    expect(app.speech.spoken.last, startsWith('Die Maus ist klein'));
    while (find.byKey(const Key('bigLetter')).evaluate().isEmpty) {
      await tester.tap(find.byKey(const Key('meetNext')));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const Key('meetNext')));
    await settle();

    // 2. Hör-Detektiv: the word is spoken, the child picks the position.
    await openStation(LetterStation.listen);
    final c = course();
    final unit = c.letters.firstWhere((u) => u.id == 'm');
    for (var i = 0; i < unit.detective.length; i++) {
      final word = app.speech.spoken.last;
      final d = unit.detective.firstWhere((d) => d.word == word);
      await tester.tap(find.byKey(Key('pos_${d.position.name}')));
      await tester.pumpAndSettle();
      await next();
    }
    await settle();

    // 3. Buchstaben fangen: one wrong tap, then all M and m.
    await openStation(LetterStation.find);
    final bubbles = List.generate(12, (i) => find.byKey(Key('bubble_$i')));
    String label(Finder b) =>
        tester.widget<Text>(find.descendant(of: b, matching: find.byType(Text))).data!;
    final wrong = bubbles.firstWhere((b) => !['M', 'm'].contains(label(b)));
    await tester.tap(wrong);
    await tester.pumpAndSettle();
    for (final b in bubbles.where((b) => ['M', 'm'].contains(label(b))).toList()) {
      await tester.tap(b);
      await tester.pump(const Duration(milliseconds: 300));
    }
    await tester.pump(const Duration(seconds: 1));
    await settle();

    // 3b. Nachspuren: M without a slip, m with one slip off the line.
    await openStation(LetterStation.trace);
    Future<void> trace(String text, {bool slip = false}) async {
      final canvas = find.byKey(const Key('traceCanvas'));
      final fit = TraceFit(tester.getSize(canvas), TraceLayout.of(text)!);
      final topLeft = tester.getTopLeft(canvas);
      Offset px(Offset u) => topLeft + fit.toPx(u);
      for (final (i, st) in TraceLayout.of(text)!.strokes.indexed) {
        var g = await tester.startGesture(px(st.points.first));
        for (final (j, p) in st.points.indexed.skip(1)) {
          if (slip && i == 0 && j == st.points.length ~/ 2) {
            await g.moveTo(px(p + const Offset(0.9, 0)));
            await g.up();
            g = await tester.startGesture(px(st.points[j - 1]));
          }
          await g.moveTo(px(p));
        }
        await g.up();
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const Key('roundNext')));
      await tester.pumpAndSettle();
    }

    await trace('M');
    await trace('m', slip: true);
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
    for (var i = 0; i < c.readWords(unit).length; i++) {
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

    // 6. Lesen üben: syllable carpet, many words, list for home.
    await openStation(LetterStation.practice);
    await tester.tap(find.byKey(const Key('carpet_Mo')));
    await tester.pump();
    expect(app.speech.spoken.last, 'Mo');
    await tester.tap(find.byKey(const Key('practice_Oma')));
    await tester.pump();
    expect(app.speech.spoken.last, 'Oma');
    final share = find.byKey(const Key('practiceShare'));
    await tester.ensureVisible(share);
    await tester.pumpAndSettle();
    await tester.tap(share);
    await tester.pumpAndSettle();
    expect(app.sharing.shared.single, contains('Ma-ma'));
    expect(app.sharing.shared.single, contains('Ma   Me   Mi'));
    await tester.tap(find.byKey(const Key('practiceDone')));
    await settle();

    final stars = await tester.runAsync(
      () => app.services.progress.all(ProgressType.letterStation),
    );
    expect(stars!['m:meet']?.stars, 3);
    expect(stars['m:find']?.stars, 2, reason: 'one wrong tap');
    expect(stars['m:trace']?.stars, 2, reason: 'one slip off the line');
    expect(stars['m:read']?.stars, 3);
    expect(stars.keys.where((k) => k.startsWith('m:')), hasLength(7));
    await tester.scrollUntilVisible(
      find.byKey(const Key('letterDone')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('🏆 Buchstabe geschafft!'), findsOneWidget);
  });
}
