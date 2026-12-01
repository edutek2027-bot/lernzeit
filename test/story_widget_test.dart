import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/data/progress_repository.dart';
import 'package:lernzeit/services/audio_service.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  const prefs = <String, Object>{'language': 'tr', 'profile': '{"name":"Elif","avatar":"🐨"}'};

  testWidgets('library opens in German and can switch to Turkish', (tester) async {
    final app = await TestApp.start(tester, prefs: prefs);
    await app.pump(tester);

    await tester.tap(find.byKey(const Key('storiesButton')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hikâyeler'), findsWidgets);
    expect(find.byKey(const Key('story_de-flo-und-der-dunkle-wald')), findsOneWidget);
    expect(find.byKey(const Key('story_tr-minik-kaplumbaga-tosbi')), findsNothing);

    await tester.tap(find.byKey(const Key('storyLang_tr')));
    await tester.pumpAndSettle();
    expect(app.state.storyLanguage, 'tr');
    expect(find.byKey(const Key('story_tr-minik-kaplumbaga-tosbi')), findsOneWidget);
    expect(find.byKey(const Key('story_de-flo-und-der-dunkle-wald')), findsNothing);
  });

  testWidgets('a story is read to the end, earns a star and can be replayed', (tester) async {
    final app = await TestApp.start(tester, prefs: prefs);
    await app.pump(tester);
    await tester.tap(find.byKey(const Key('storiesButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('story_de-flo-und-der-dunkle-wald')));
    await tester.pumpAndSettle();

    // The silent voice finishes each sentence instantly, so the story ends.
    expect(app.speech.spoken.first, startsWith('Flo ist ein kleiner Fuchs'));
    expect(find.byKey(const Key('storyFinished')), findsOneWidget);
    expect(app.audio.played, contains(SoundEffect.reward));
    final progress = await tester.runAsync(
      () => app.services.progress.get(ProgressType.story, 'de-flo-und-der-dunkle-wald'),
    );
    expect(progress?.stars, 1);

    // The first finished story earns a badge, celebrated in a dialog.
    expect(find.byKey(const Key('newBadgesDialog')), findsOneWidget);
    expect(find.text('İlk hikâye'), findsOneWidget);
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();

    // Speed and text toggles are available.
    await tester.tap(find.text('1.25×'));
    await tester.pumpAndSettle();
    final speed = tester.widget<SegmentedButton<double>>(find.byType(SegmentedButton<double>));
    expect(speed.selected, {1.25});
    await tester.tap(find.byKey(const Key('toggleText')));
    await tester.pumpAndSettle();
    expect(find.text('Flo ist ein kleiner Fuchs mit einem buschigen roten Schwanz.'), findsNothing);

    // Back in the library the story shows as finished.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Dinlendi'), findsOneWidget);
  });

  testWidgets('child can switch music and effects off', (tester) async {
    final app = await TestApp.start(tester, prefs: prefs);
    await app.pump(tester);
    await tester.tap(find.byKey(const Key('profileButton')));
    await tester.pumpAndSettle();
    for (final key in ['soundMusic', 'soundEffects']) {
      await tester.scrollUntilVisible(
        find.byKey(Key(key)),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }
    expect(app.state.sound.music, isFalse);
    expect(app.state.sound.effects, isFalse);
    await app.audio.playEffect(SoundEffect.correct);
    expect(app.audio.played, isEmpty);
  });
}
