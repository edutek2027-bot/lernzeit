import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/data/progress_repository.dart';
import 'package:lernzeit/models/word_pack.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  const prefs = <String, Object>{'language': 'tr', 'profile': '{"name":"Elif","avatar":"🐨"}'};

  WordPack animals() => WordPack.fromJson(
    jsonDecode(File('assets/content/word_packs/animals.json').readAsStringSync()),
  );

  testWidgets('a full memory game is played, saved and earns a badge', (tester) async {
    final app = await TestApp.start(tester, prefs: prefs);
    await app.pump(tester);

    await tester.tap(find.byKey(const Key('memoryButton')));
    await tester.pumpAndSettle();
    // German is the default learning language.
    expect(app.state.wordLanguage, 'de');
    expect(find.textContaining('der Hund'), findsOneWidget);

    await tester.tap(find.byKey(const Key('pack_animals')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('board_small')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('card_7')), findsOneWidget);
    expect(find.byKey(const Key('card_8')), findsNothing);

    // Map what is printed on a card (emoji or German word) to its word id.
    final pack = animals();
    final idOf = <String, String>{
      for (final w in pack.words) ...{w.emoji!: w.id, w.inLanguage('de'): w.id},
    };
    String readCard(int i) => tester
        .widgetList<Text>(
          find.descendant(of: find.byKey(Key('card_$i')), matching: find.byType(Text)),
        )
        .first
        .data!;
    Future<String> flip(int i) async {
      await tester.tap(find.byKey(Key('card_$i')));
      await tester.pump(); // starts the flip animation
      await tester.pump(const Duration(milliseconds: 500));
      final shown = readCard(i);
      return idOf[shown] ?? (throw StateError('card $i shows "$shown"'));
    }

    // A simple player with perfect memory.
    final known = <int, String>{};
    final matched = <int>{};
    while (matched.length < 8) {
      // Two remembered cards belong together: open them.
      final pair = [
        for (final e in known.entries)
          for (final f in known.entries)
            if (e.key < f.key && e.value == f.value) [e.key, f.key],
      ].firstOrNull;
      if (pair != null) {
        await flip(pair[0]);
        await flip(pair[1]);
        matched.addAll(pair);
        known
          ..remove(pair[0])
          ..remove(pair[1]);
        continue;
      }
      final a = List.generate(
        8,
        (i) => i,
      ).firstWhere((i) => !matched.contains(i) && !known.containsKey(i));
      final idA = await flip(a);
      final partner = known.entries.where((e) => e.value == idA && e.key != a).firstOrNull?.key;
      if (partner != null) {
        await flip(partner);
        matched.addAll([a, partner]);
        known.remove(partner);
        continue;
      }
      known[a] = idA;
      final b = List.generate(
        8,
        (i) => i,
      ).firstWhere((i) => !matched.contains(i) && !known.containsKey(i));
      final idB = await flip(b);
      if (idA == idB) {
        matched.addAll([a, b]);
        known.remove(a);
      } else {
        known[b] = idB;
        await tester.pump(const Duration(seconds: 2)); // cards turn back
      }
    }
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('memoryResult')), findsOneWidget);
    // Every flip pronounced the word in German.
    final german = pack.words.map((w) => w.inLanguage('de')).toSet();
    expect(app.speech.spoken, isNotEmpty);
    expect(app.speech.spoken.every(german.contains), isTrue, reason: '${app.speech.spoken}');
    final entry = await tester.runAsync(
      () => app.services.progress.get(ProgressType.wordPack, 'animals:small'),
    );
    expect(entry?.stars, greaterThan(0));

    await tester.tap(find.text('Kelime paketlerine dön'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('newBadgesDialog')), findsOneWidget);
    expect(find.text('İlk eşleştirme'), findsOneWidget);
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pack_animals')), findsOneWidget);
    // Let the last button press's short UI timers run out before teardown.
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('learning language can be switched to English', (tester) async {
    final app = await TestApp.start(tester, prefs: prefs);
    await app.pump(tester);
    await tester.tap(find.byKey(const Key('memoryButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('wordLang_en')));
    await tester.pumpAndSettle();
    expect(app.state.wordLanguage, 'en');
    expect(find.textContaining('dog'), findsOneWidget);
  });

  testWidgets('badges screen lists earned and locked badges', (tester) async {
    final app = await TestApp.start(tester, prefs: prefs);
    await tester.runAsync(
      () => app.services.progress.recordCompletion(ProgressType.story, 'de-x', stars: 1),
    );
    await app.pump(tester);
    await tester.tap(find.byKey(const Key('badgesButton')));
    await tester.pumpAndSettle();
    expect(find.text('Rozetlerim'), findsNothing); // title has an emoji prefix
    expect(find.byKey(const Key('badge_first-story')), findsOneWidget);
    expect(find.text('Henüz kazanılmadı'), findsNothing); // shown only to screen readers
    expect(find.text('İlk hikâye'), findsOneWidget);
  });
}
