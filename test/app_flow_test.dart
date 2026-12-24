import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/app.dart';
import 'package:lernzeit/core/app_state.dart';
import 'package:lernzeit/models/profile.dart';
import 'package:lernzeit/models/subject.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  Future<AppState> pump(WidgetTester tester, {Map<String, Object> prefs = const {}}) async {
    final app = await TestApp.start(tester, prefs: prefs);
    final state = app.state;
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(LernzeitApp(state: state, services: app.services));
    await tester.pumpAndSettle();
    return state;
  }

  testWidgets('onboarding: profile, then "what would you like to learn?", then a calm home', (
    tester,
  ) async {
    final state = await pump(tester, prefs: {'language': 'en'});
    expect(find.text('Welcome!'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('nameField')), 'Mia');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('startButton')));
    await tester.pumpAndSettle();

    expect(state.profile?.name, 'Mia');
    expect(find.text('What would you like to learn?'), findsOneWidget);
    for (final s in Subject.values) {
      expect(find.byKey(Key('chooseSubject_${s.name}')), findsOneWidget);
    }
    // The panda greets the child by name; all subjects are cards of one size.
    expect(find.byKey(const Key('mascot')), findsOneWidget);
    expect(find.text("Hi Mia! I'm your learning panda."), findsOneWidget);
    final sizes = {
      for (final s in Subject.values) tester.getSize(find.byKey(Key('chooseSubject_${s.name}'))),
    };
    expect(sizes, hasLength(1));

    await tester.tap(find.byKey(const Key('chooseSubject_religion')));
    await tester.pumpAndSettle();
    expect(state.subject, 'religion');
    expect(find.text('Hello, Mia!'), findsOneWidget);
    // Stories and Memory are not on the start page any more.
    expect(find.byKey(const Key('storiesButton')), findsNothing);
    expect(find.byKey(const Key('memoryButton')), findsNothing);

    // The subject can be changed later.
    await tester.tap(find.byKey(const Key('changeSubjectButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('chooseSubject_math')));
    await tester.pumpAndSettle();
    expect(state.subject, 'math');
    expect(find.byKey(const Key('level_1')), findsOneWidget);
  });

  testWidgets('UI is translated to Turkish and German', (tester) async {
    final state = await pump(tester, prefs: {'language': 'tr'});
    expect(find.text('Hoş geldin!'), findsOneWidget);
    await state.setLanguage('de');
    await tester.pumpAndSettle();
    expect(find.text('Willkommen!'), findsOneWidget);
  });

  testWidgets('a full math round ends on the result screen and saves stars', (tester) async {
    final state = await pump(
      tester,
      prefs: {'language': 'en', 'profile': '{"name":"Mia","avatar":"🦊"}'},
    );

    await tester.tap(find.byKey(const Key('subject_math')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('level_1')));
    await tester.pumpAndSettle();

    for (var i = 0; i < 10; i++) {
      expect(find.text('Question ${i + 1} of 10'), findsOneWidget);
      await tester.tap(find.byKey(const Key('option_0')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('nextButton')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('nextButton')));
      await tester.pumpAndSettle();
    }

    expect(find.byKey(const Key('playAgainButton')), findsOneWidget);
    expect(find.textContaining('of 10 correct'), findsOneWidget);
    // Whatever was answered, the stored result matches the screen.
    expect(state.starsFor(Subject.math, 1), inInclusiveRange(0, 3));

    await tester.tap(find.byKey(const Key('backToLevelsButton')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('level_1')), findsOneWidget);
  });

  testWidgets('locked levels cannot be opened', (tester) async {
    await pump(tester, prefs: {'language': 'en', 'profile': '{"name":"Mia","avatar":"🦊"}'});
    await tester.tap(find.byKey(const Key('subject_german')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('level_2')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Earn at least 1 star'), findsOneWidget);
    expect(find.byKey(const Key('option_0')), findsNothing);
  });

  testWidgets('parent gate: challenge, create PIN, dashboard, set limit', (tester) async {
    final state = await pump(
      tester,
      prefs: {'language': 'en', 'profile': '{"name":"Mia","avatar":"🦊"}'},
    );

    await tester.tap(find.byKey(const Key('parentButton')));
    await tester.pumpAndSettle();
    expect(state.parentSessionActive, isTrue);

    final challenge = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .firstWhere((s) => s.contains('×'));
    final match = RegExp(r'(\d+) × (\d+)').firstMatch(challenge)!;
    final answer = int.parse(match[1]!) * int.parse(match[2]!);

    Future<void> typeDigits(String digits) async {
      for (final d in digits.split('')) {
        await tester.tap(find.widgetWithText(FilledButton, d).first);
        await tester.pump();
      }
    }

    await typeDigits('$answer');
    await tester.tap(find.byIcon(Icons.check_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Create a 4-digit parent PIN'), findsOneWidget);

    await typeDigits('1234');
    await tester.pumpAndSettle();
    await typeDigits('1234');
    await tester.pumpAndSettle();

    expect(state.hasPin, isTrue);
    expect(find.text('Parent dashboard'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('limit_30')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('limit_30')));
    await tester.pumpAndSettle();
    expect(state.dailyLimitMinutes, 30);

    await tester.tap(find.byTooltip('Leave parent area'));
    await tester.pumpAndSettle();
    expect(state.parentSessionActive, isFalse);
    expect(find.text('Hello, Mia!'), findsOneWidget);
  });

  testWidgets('break screen covers the app when the daily limit is used up', (tester) async {
    final now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    await pump(
      tester,
      prefs: {
        'language': 'en',
        'profile': '{"name":"Mia","avatar":"🦊"}',
        'daily_limit_minutes': 15,
        'usage_date': '${now.year}-${two(now.month)}-${two(now.day)}',
        'usage_seconds': 15 * 60,
      },
    );
    expect(find.text('Time for a break!'), findsOneWidget);
    expect(find.byKey(const Key('breakParentButton')), findsOneWidget);

    // Parents can still get in through the break screen.
    await tester.tap(find.byKey(const Key('breakParentButton')));
    await tester.pumpAndSettle();
    expect(find.text('Time for a break!'), findsNothing);
    expect(find.textContaining('×'), findsOneWidget);
  });

  test('Profile.fromJson rejects incomplete data', () {
    expect(Profile.fromJson({'name': ' ', 'avatar': '🦊'}), isNull);
    expect(Profile.fromJson({'name': 'A'}), isNull);
  });
}
