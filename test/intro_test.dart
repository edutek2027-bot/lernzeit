import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/app.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  Future<TestApp> startWithoutSettling(WidgetTester tester, Map<String, Object> prefs) async {
    final app = await TestApp.start(tester, prefs: prefs);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(LernzeitApp(state: app.state, services: app.services));
    return app;
  }

  testWidgets('intro greets in the chosen language, then shows home', (tester) async {
    await startWithoutSettling(tester, {
      'language': 'de',
      'profile': '{"name":"Elif","avatar":"🐨"}',
    });
    await tester.pump(const Duration(milliseconds: 1800));
    expect(find.byKey(const Key('introScreen')), findsOneWidget);
    expect(find.text('Schön, dass du wieder da bist, Elif!'), findsOneWidget);
    expect(find.text('Lernen macht Spaß!'), findsOneWidget);
    expect(find.textContaining('hoş geldin'), findsNothing);

    await tester.pumpAndSettle();
    expect(find.byKey(const Key('introScreen')), findsNothing);
    expect(find.text('Hallo, Elif!'), findsOneWidget);
  });

  testWidgets('tapping skips the intro', (tester) async {
    await startWithoutSettling(tester, {
      'language': 'tr',
      'profile': '{"name":"Elif","avatar":"🐨"}',
    });
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('introScreen')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Merhaba, Elif!'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('first start: intro, then the welcome form', (tester) async {
    await startWithoutSettling(tester, {'language': 'en'});
    await tester.pump(const Duration(milliseconds: 1800));
    expect(find.byKey(const Key('introGreeting')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('nameField')), findsOneWidget);
  });
}
