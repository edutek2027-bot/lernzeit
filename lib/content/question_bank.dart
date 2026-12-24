import 'dart:math';

import '../l10n/app_localizations.dart';
import '../models/question.dart';
import '../models/subject.dart';
import 'math_generator.dart';
import 'values_content.dart';
import 'vocabulary.dart';

/// Builds a round of questions for a subject and level in the UI language.
class QuestionBank {
  QuestionBank({Random? random}) : _rng = random ?? Random();

  final Random _rng;

  static const _ttsLanguage = {'de': 'de-DE', 'en': 'en-US', 'tr': 'tr-TR'};

  List<Question> build({
    required Subject subject,
    required int level,
    required AppLocalizations l,
  }) {
    RangeError.checkValueInInterval(level, 1, subject.levelCount, 'level');
    final ui = l.localeName.split('_').first;
    return switch (subject) {
      Subject.math => MathGenerator(_rng).round(level, prompt: l.promptCalculate),
      Subject.german => _vocab(level, target: 'de', ui: ui, l: l),
      Subject.english => _vocab(level, target: 'en', ui: ui, l: l),
      Subject.religion => _values(level, ui: ui, l: l),
    };
  }

  List<Question> _vocab(
    int level, {
    required String target,
    required String ui,
    required AppLocalizations l,
  }) {
    final items = vocabularyLevels[level - 1];
    final order = [...items]..shuffle(_rng);
    return [for (final item in order) _vocabQuestion(item, items, target, ui, l)];
  }

  Question _vocabQuestion(
    VocabItem item,
    List<VocabItem> pool,
    String target,
    String ui,
    AppLocalizations l,
  ) {
    final distractors =
        ([...pool]
              ..remove(item)
              ..shuffle(_rng))
            .take(3);
    final choices = [item, ...distractors]..shuffle(_rng);
    final word = item.inLanguage(target);
    // Show the meaning in the child's language unless it is the same language.
    final translation = ui == target ? null : '$word = ${item.inLanguage(ui)}';
    final pictureToWord = _rng.nextBool();
    return Question(
      prompt: pictureToWord ? l.promptWhatIsThis : l.promptWhichPicture,
      visual: pictureToWord ? item.emoji : word,
      options: [for (final c in choices) pictureToWord ? c.inLanguage(target) : c.emoji],
      optionsAreVisual: !pictureToWord,
      correctIndex: choices.indexOf(item),
      explanation: translation,
      speakText: word,
      speakLanguage: _ttsLanguage[target],
      visualSyllables: pictureToWord ? null : item.syllablesIn(target),
      optionSyllables: pictureToWord && target == 'de'
          ? [for (final c in choices) c.syllablesIn(target)!]
          : null,
    );
  }

  List<Question> _values(int level, {required String ui, required AppLocalizations l}) {
    final items = [...valuesLevels[level - 1]]..shuffle(_rng);
    return [for (final item in items) _valuesQuestion(item, ui, l)];
  }

  Question _valuesQuestion(ValuesItem item, String ui, AppLocalizations l) {
    final correct = item.options.first;
    final options = [...item.options]..shuffle(_rng);
    return Question(
      prompt: l.promptWhatWouldYouDo,
      visual: '${item.emoji}\n${item.situation.resolve(ui)}',
      options: [for (final o in options) o.resolve(ui)],
      correctIndex: options.indexOf(correct),
      explanation: item.lesson.resolve(ui),
    );
  }

  /// Stars for a finished round: 3 for ≥ 90 %, 2 for ≥ 70 %, 1 for ≥ 50 %.
  static int starsFor(int correct, int total) {
    if (total <= 0) return 0;
    final ratio = correct / total;
    if (ratio >= 0.9) return 3;
    if (ratio >= 0.7) return 2;
    if (ratio >= 0.5) return 1;
    return 0;
  }
}
