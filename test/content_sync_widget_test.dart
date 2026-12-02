import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'content_sync_test.dart' show FakeServer;
import 'helpers.dart';

void main() {
  const prefs = <String, Object>{'language': 'tr', 'profile': '{"name":"Elif","avatar":"🐨"}'};

  testWidgets('new content is installed in the background and appears in the library', (
    tester,
  ) async {
    final server = FakeServer();
    final app = await TestApp.start(tester, prefs: prefs, client: server.client);
    await app.pump(tester);
    // The automatic check after start-up runs against the fake server.
    await tester.runAsync(() async {
      while (app.services.contentSync.isRunning || app.services.contentSync.lastResult == null) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    await tester.pumpAndSettle();
    expect(app.services.contentSync.lastResult?.storiesAdded, server.publishedStories);

    await tester.tap(find.byKey(const Key('storiesButton')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('story_de-der-kleine-drache-fridolin')), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('memoryButton')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('pack_food')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('pack_food')), findsOneWidget);
  });

  testWidgets('parents can check for content from the dashboard', (tester) async {
    final server = FakeServer();
    final app = await TestApp.start(tester, prefs: prefs, client: server.client);
    await tester.runAsync(() async {
      await app.state.setPin('1234');
      await app.services.contentSync.sync(); // already installed before opening
    });
    await app.pump(tester);

    await tester.tap(find.byKey(const Key('parentButton')));
    await tester.pumpAndSettle();
    for (final d in '1234'.split('')) {
      await tester.tap(find.widgetWithText(FilledButton, d).first);
      await tester.pump();
    }
    await tester.pumpAndSettle();

    final button = find.byKey(const Key('contentUpdateButton'));
    await tester.scrollUntilVisible(button, 300, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    expect(find.textContaining('Son kontrol:'), findsOneWidget);
    await tester.tap(button);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
    expect(find.text('Her şey güncel.'), findsOneWidget);

    server.offline = true;
    await tester.tap(button);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
    expect(find.textContaining('İnternet bağlantısı yok'), findsOneWidget);
  });

  testWidgets('prophet stories open from Religious Education; music can be toggled', (
    tester,
  ) async {
    final server = FakeServer();
    final app = await TestApp.start(tester, prefs: prefs, client: server.client);
    await tester.runAsync(() => app.services.contentSync.sync());
    await app.pump(tester);

    expect(app.state.sound.music, isTrue);
    await tester.tap(find.byKey(const Key('musicButton')));
    await tester.pump();
    expect(app.state.sound.music, isFalse);
    expect(find.byIcon(Icons.music_off_rounded), findsOneWidget);

    await tester.tap(find.byKey(const Key('subject_religion')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('prophetStoriesButton')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Peygamber Kıssaları'), findsOneWidget);
    expect(find.byKey(const Key('story_tr-kissa-nuh-ilkokul')), findsOneWidget);
    expect(find.byKey(const Key('story_tr-kissa-nuh-ortaokul')), findsNothing);
    // Only Turkish versions exist, so no language chips are shown.
    expect(find.byKey(const Key('storyLang_de')), findsNothing);
  });
}
