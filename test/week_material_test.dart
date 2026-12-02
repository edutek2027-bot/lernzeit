import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/data/progress_repository.dart';
import 'package:lernzeit/models/curriculum.dart';
import 'package:lernzeit/models/story.dart' show ContentFormatException;
import 'package:lernzeit/models/week_plan.dart';
import 'package:lernzeit/screens/curriculum/week_topic_screen.dart';
import 'package:lernzeit/screens/curriculum/worksheet_screen.dart';
import 'package:lernzeit/screens/profile_style_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

WeekTopic bundled(String id) =>
    WeekTopic.fromJson(jsonDecode(File('assets/content/weeks/$id.json').readAsStringSync()));

const labels = (
  goals: 'GOALS',
  info: 'INFO',
  concepts: 'TERMS',
  worksheet: 'SHEET',
  questions: 'QUESTIONS',
  links: 'LINKS',
);

void main() {
  group('teacher info, worksheet and research link', () {
    LearningMaterial? parse(Map<String, Object?> json) => LearningMaterial.fromJson(json);

    test('parse and write back', () {
      final items = [
        {
          'id': 'i',
          'type': 'info',
          'body': {'de': 'Bring ein Foto mit.'},
        },
        {
          'id': 'l',
          'type': 'link',
          'title': {'de': 'RIS'},
          'url': 'https://www.ris.bka.gv.at/x',
          'task': {'de': 'Finde Artikel 14.'},
        },
        {
          'id': 'w',
          'type': 'worksheet',
          'title': {'de': 'AB'},
          'tasks': [
            {'de': 'Aufgabe 1'},
            {'de': 'Aufgabe 2'},
          ],
          'pdfUrl': 'https://example.org/ab.pdf',
        },
      ];
      for (final json in items) {
        final m = parse(json)!;
        expect(m.toJson(), json);
      }
      expect(parse(items[2]), isA<Worksheet>().having((w) => w.tasks.length, 'tasks', 2));
    });

    test('links must be https; a worksheet needs tasks and a PDF', () {
      expect(
        () => parse({
          'id': 'l',
          'type': 'link',
          'title': {'de': 'X'},
          'url': 'http://example.org',
        }),
        throwsA(isA<ContentFormatException>()),
      );
      expect(
        () => parse({
          'id': 'l',
          'type': 'link',
          'title': {'de': 'X'},
        }),
        throwsA(isA<ContentFormatException>()),
      );
      expect(
        () => parse({
          'id': 'w',
          'type': 'worksheet',
          'title': {'de': 'X'},
          'tasks': [],
        }),
        throwsA(isA<ContentFormatException>()),
      );
      expect(
        () => parse({
          'id': 'w',
          'type': 'worksheet',
          'title': {'de': 'X'},
          'tasks': ['A'],
          'pdfUrl': 'https://example.org/x.exe',
        }),
        throwsA(isA<ContentFormatException>()),
      );
    });

    test('every week has a worksheet: its own or one made from its content', () {
      final nms3 = bundled('religion-islam-nms3-w01');
      expect(WorksheetBuilder.of(nms3).single.id, 'arbeitsblatt-wer-bin-ich');

      final vs2 = bundled('religion-islam-vs2-w01');
      final auto = WorksheetBuilder.of(vs2).single;
      expect(auto.id, WorksheetBuilder.autoId);
      expect(auto.title.de, startsWith('Arbeitsblatt: '));
      expect(auto.tasks.map((t) => t.de), contains(startsWith('Erkläre mit eigenen Worten')));
      expect(auto.tasks.last.de, startsWith('Was nimmst du aus dieser Woche mit?'));
    });

    test('the share text has the topic, worksheet, questions and links – no answers', () {
      final week = bundled('religion-islam-nms3-w01');
      final text = WeekSummary.text(week, 'de', labels);
      expect(text, startsWith('🧩 Muslimisch und österreichisch'));
      for (final part in [
        'GOALS',
        '✓ Ich kann über meine verschiedenen Zugehörigkeiten sprechen.',
        'INFO',
        'TERMS',
        '• die Religionsfreiheit',
        'SHEET – Arbeitsblatt: Wer bin ich?',
        '1. Schreibe fünf Dinge auf',
        'QUESTIONS',
        'Seit wann ist der Islam in Österreich gesetzlich anerkannt?',
        'LINKS',
        'https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=Bundesnormen&Gesetzesnummer=10000006',
      ]) {
        expect(text, contains(part));
      }
      expect(text, isNot(contains('seit 1912')), reason: 'answer options are not shared');
    });
  });

  group('week page', () {
    const profile = '{"name":"Can","avatar":"🦊","grade":"nms3"}';

    Future<TestApp> openWeek(WidgetTester tester) async {
      final app = await TestApp.start(
        tester,
        prefs: {'language': 'de', 'profile': profile},
        clock: () => DateTime(2026, 9, 8, 9),
      );
      await app.pump(tester);
      final course = await tester.runAsync(
        () => app.services.courses.byId('religion-islam-nms3-2026-27'),
      );
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      nav.push(
        MaterialPageRoute<void>(
          builder: (_) =>
              WeekTopicScreen(course: course!, week: bundled('religion-islam-nms3-w01')),
        ),
      );
      await tester.pumpAndSettle();
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      return app;
    }

    Future<void> scrollTo(WidgetTester tester, Finder finder) async {
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find
            .descendant(of: find.byType(WeekTopicScreen), matching: find.byType(Scrollable))
            .first,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('share the week; no language chips; teacher info on top', (tester) async {
      final app = await openWeek(tester);
      expect(find.byKey(const Key('curriculumLang_de')), findsNothing);
      expect(find.text('Hinweis der Lehrkraft'), findsOneWidget);

      await tester.tap(find.byKey(const Key('shareWeek')));
      await tester.pumpAndSettle();
      expect(app.sharing.shared.single, startsWith('🧩 Muslimisch und österreichisch'));
      expect(app.sharing.shared.single, contains('Arbeitsblatt: Wer bin ich?'));
      expect(app.sharing.shared.single, contains('Fragen zum Thema'));

      final questions = find.byKey(const Key('weekQuestions'));
      await scrollTo(tester, questions);
      await tester.tap(questions);
      await tester.pumpAndSettle();
      expect(find.textContaining('Seit wann ist der Islam'), findsOneWidget);
    });

    testWidgets('a research link asks first, then opens in the browser', (tester) async {
      final app = await openWeek(tester);
      final link = find.byKey(const Key('material_link-staatsgrundgesetz'));
      await scrollTo(tester, link);
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(find.text('Webseite öffnen?'), findsOneWidget);
      expect(find.textContaining('www.ris.bka.gv.at'), findsWidgets);
      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();
      expect(app.sharing.opened, isEmpty);

      await tester.tap(link);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('openLinkOk')));
      await tester.pumpAndSettle();
      expect(app.sharing.opened.single.host, 'www.ris.bka.gv.at');
    });

    testWidgets('worksheet: write answers, share them, finish', (tester) async {
      final app = await openWeek(tester);
      final sheet = find.byKey(const Key('material_arbeitsblatt-wer-bin-ich'));
      await scrollTo(tester, sheet);
      expect(find.text('Arbeitsblatt · 5 Aufgaben'), findsOneWidget);
      await tester.tap(sheet);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('worksheetTask_0')), findsOneWidget);
      expect(find.text('Arbeitsblatt: Wer bin ich?'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('worksheetAnswer_0')), 'Familie, Deutsch');
      await tester.tap(find.byKey(const Key('worksheetShare')));
      await tester.pumpAndSettle();
      expect(app.sharing.shared.single, contains('→ Familie, Deutsch'));

      await tester.scrollUntilVisible(
        find.byKey(const Key('worksheetDone')),
        300,
        scrollable: find
            .descendant(of: find.byType(WorksheetScreen), matching: find.byType(Scrollable))
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('worksheetDone')));
      await tester.pumpAndSettle();
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump();
      }
      final done = await tester.runAsync(
        () => app.services.progress.get(
          ProgressType.material,
          'religion-islam-nms3-w01:arbeitsblatt-wer-bin-ich',
        ),
      );
      expect(done?.completed, isTrue);
    });
  });

  testWidgets('the text language is chosen in the profile settings', (tester) async {
    final app = await TestApp.start(
      tester,
      prefs: {'language': 'de', 'profile': '{"name":"Can","avatar":"🦊","grade":"nms3"}'},
    );
    await app.pump(tester);
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(MaterialPageRoute<void>(builder: (_) => const ProfileStyleScreen()));
    await tester.pumpAndSettle();
    final tr = find.byKey(const Key('curriculumLang_tr'));
    await tester.scrollUntilVisible(
      tr,
      200,
      scrollable: find
          .descendant(of: find.byType(ProfileStyleScreen), matching: find.byType(Scrollable))
          .first,
    );
    await tester.tap(tr);
    await tester.pumpAndSettle();
    expect(app.state.curriculumLanguage, 'tr');
  });
}
