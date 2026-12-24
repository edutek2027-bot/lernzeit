import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/content/question_bank.dart';
import 'package:lernzeit/content/vocabulary.dart';
import 'package:lernzeit/l10n/app_localizations.dart';
import 'package:lernzeit/models/question.dart';
import 'package:lernzeit/models/subject.dart';
import 'package:lernzeit/screens/quiz_screen.dart';
import 'package:lernzeit/widgets/syllable_text.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Two German word questions: read the word → picture, picture → word.
class _FixedBank extends QuestionBank {
  @override
  List<Question> build({
    required Subject subject,
    required int level,
    required AppLocalizations l,
  }) => const [
    Question(
      prompt: 'Welches Bild passt?',
      visual: 'die Banane',
      options: ['🍎', '🍌', '🍓', '🍇'],
      optionsAreVisual: true,
      correctIndex: 1,
      speakText: 'die Banane',
      speakLanguage: 'de-DE',
      visualSyllables: 'die Ba-na-ne',
    ),
    Question(
      prompt: 'Was ist das?',
      visual: '🍓',
      options: ['der Apfel', 'die Erdbeere', 'die Traube', 'der Käse'],
      correctIndex: 1,
      speakText: 'die Erdbeere',
      speakLanguage: 'de-DE',
      optionSyllables: ['der Ap-fel', 'die Erd-bee-re', 'die Trau-be', 'der Kä-se'],
    ),
  ];
}

void main() {
  test('German words come with syllables; the marks are not shown', () {
    for (final level in vocabularyLevels) {
      for (final item in level) {
        expect(item.de, isNot(contains('-')));
        expect(item.syllablesIn('de')!.replaceAll('-', ''), item.de);
        expect(item.syllablesIn('en'), isNull);
      }
    }
    final banana = vocabularyLevels[1].firstWhere((i) => i.emoji == '🍌');
    expect(banana.syllablesIn('de'), 'die Ba-na-ne');
  });

  test('vocabulary questions carry the syllables for German only', () async {
    final l = await AppLocalizations.delegate.load(const Locale('de'));
    final qs = QuestionBank(random: Random(3)).build(subject: Subject.german, level: 2, l: l);
    for (final q in qs) {
      expect(q.isWordQuestion, isTrue);
      if (q.optionsAreVisual) {
        expect(q.visualSyllables!.replaceAll('-', ''), q.visual);
      } else {
        expect([for (final s in q.optionSyllables!) s.replaceAll('-', '')], q.options);
      }
    }
    final en = QuestionBank(random: Random(3)).build(subject: Subject.english, level: 2, l: l);
    expect(en.every((q) => q.visualSyllables == null && q.optionSyllables == null), isTrue);
  });

  testWidgets('tap a word to hear it; "Weiter" is visible right after choosing', (tester) async {
    final app = await TestApp.start(
      tester,
      prefs: {
        'language': 'de',
        'profile': '{"name":"Uli","avatar":"🦊","grade":"vs1"}',
        'subject': 'german',
      },
    );
    await app.pump(tester);
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => QuizScreen(subject: Subject.german, level: 2, bank: _FixedBank()),
          ),
        );
    await tester.pumpAndSettle();

    // 1. The word in syllable colours; tapping it reads it aloud.
    expect(find.byType(SyllableText), findsOneWidget);
    await tester.tap(find.byKey(const Key('wordListen')));
    await tester.pump();
    expect(app.speech.spoken.last, 'die Banane');

    await tester.tap(find.byKey(const Key('option_1')));
    await tester.pumpAndSettle();
    final screen = tester.getRect(find.byType(Scaffold).last);
    final next = find.byKey(const Key('nextButton'));
    expect(screen.contains(tester.getCenter(next)), isTrue, reason: 'no scrolling needed');
    await tester.tap(next);
    await tester.pumpAndSettle();

    // 2. Every word answer has its own speaker button.
    expect(find.byType(SyllableText), findsNWidgets(4));
    await tester.tap(find.byKey(const Key('optionListen_2')));
    await tester.pump();
    expect(app.speech.spoken.last, 'die Traube');
    expect(find.byKey(const Key('nextButton')), findsNothing, reason: 'listening is no answer');
  });
}
