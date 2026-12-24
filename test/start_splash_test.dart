import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/main.dart';
import 'package:lernzeit/widgets/start_splash.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  testWidgets('animated start screen, then the app', (tester) async {
    final app = await TestApp.start(tester, prefs: {'language': 'de'});
    await tester.pumpWidget(SplashBoot(start: () async => (app.state, app.services)));
    expect(find.byType(StartSplash), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1300));
    expect(find.byKey(const Key('splashPanda')), findsOneWidget);
    expect(find.text('L'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.byType(StartSplash), findsNothing);
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
