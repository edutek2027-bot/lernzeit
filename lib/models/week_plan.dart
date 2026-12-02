import 'dart:math';

import 'curriculum.dart';
import 'lang_text.dart';

/// The four phases of a Wochenplan, following the lesson structure used in
/// Austrian schools: Erarbeitung/Durchführung (learn), Sicherung (practise),
/// a playful quiz, and the self-check whether the Lernziel was reached.
enum WeekPhase {
  learn('📖'),
  practice('✏️'),
  quiz('🎮'),
  check('🎯');

  const WeekPhase(this.emoji);
  final String emoji;

  /// Progress item id for this phase of [week].
  String progressId(WeekTopic week) => '${week.id}:$name';
}

/// Builds the questions of the quiz game: the week's own `quiz` questions
/// first, then questions made from its Übungen and concepts – at most
/// [maxQuestions]. Only single-tap questions (multiple choice, true/false).
class QuizBuilder {
  QuizBuilder._();

  static const maxQuestions = 10;

  static List<Exercise> build(WeekTopic week, {Random? random}) {
    final rnd = random ?? Random();
    bool single(Exercise e) => e is MultipleChoiceExercise || e is TrueFalseExercise;
    final own = [
      for (final e in week.quiz)
        if (single(e)) e,
    ]..shuffle(rnd);
    // Skip repeats: same id, or the same question as an own one.
    String text(Exercise e) => switch (e) {
      MultipleChoiceExercise(:final prompt) => prompt.de,
      TrueFalseExercise(:final statement) => statement.de,
      _ => e.id,
    };
    final ids = {for (final e in own) e.id};
    final texts = {for (final e in own) text(e)};
    final extra = [
      for (final e in _fromWeek(week))
        if (single(e) && ids.add(e.id) && texts.add(text(e))) e,
    ]..shuffle(rnd);
    final picked = [...own, ...extra].take(maxQuestions).toList()..shuffle(rnd);
    return picked;
  }

  static List<Exercise> _fromWeek(WeekTopic week) {
    final result = <Exercise>[];
    for (final e in week.exercises) {
      switch (e) {
        case MultipleChoiceExercise() || TrueFalseExercise():
          result.add(e);
        case MatchingExercise(:final pairs) when pairs.length >= 2:
          // Each pair becomes "What belongs to <left>?" with the other
          // pairs' right sides as wrong answers.
          for (var i = 0; i < pairs.length; i++) {
            final others = [
              for (var j = 0; j < pairs.length; j++)
                if (j != i) pairs[j].right,
            ];
            result.add(
              MultipleChoiceExercise(
                id: '${e.id}-q$i',
                prompt: _belongsTo(pairs[i].left),
                options: [pairs[i].right, ...others.take(3)],
                correct: 0,
              ),
            );
          }
        default:
          break;
      }
    }
    final concepts = week.materials.whereType<Concept>().toList();
    for (var i = 0; i < concepts.length; i++) {
      final c = concepts[i];
      result.add(
        TrueFalseExercise(
          id: 'concept-${c.id}-tf',
          statement: _statement(c.term, c.explanation),
          correct: true,
        ),
      );
      if (concepts.length >= 2) {
        final others = [
          for (var j = 0; j < concepts.length; j++)
            if (j != i) concepts[j].explanation,
        ];
        result.add(
          MultipleChoiceExercise(
            id: 'concept-${c.id}',
            prompt: _whatIs(c.term),
            options: [c.explanation, ...others.take(3)],
            correct: 0,
          ),
        );
      }
    }
    return result;
  }

  static LangText _belongsTo(LangText left) => LangText({
    for (final MapEntry(:key, :value) in left.values.entries)
      key: switch (key) {
        'tr' => '„$value“ ile ne eşleşir?',
        'en' => 'What goes with “$value”?',
        _ => 'Was gehört zu „$value“?',
      },
  });

  static LangText _whatIs(LangText term) => LangText({
    for (final MapEntry(:key, :value) in term.values.entries)
      key: switch (key) {
        'tr' => '„$value“ ne demektir?',
        'en' => 'What does “$value” mean?',
        _ => 'Was bedeutet „$value“?',
      },
  });

  static LangText _statement(LangText term, LangText explanation) => LangText({
    for (final MapEntry(:key, :value) in explanation.values.entries)
      key: '${term.resolve(key)}: $value',
  });
}

/// Rules of the quiz game, independent of the UI: points for speed,
/// a streak bonus, and whether the Lernziel counts as reached.
class QuizGame {
  QuizGame(this.questions) : assert(questions.isNotEmpty);

  final List<Exercise> questions;

  static const timePerQuestion = Duration(seconds: 20);
  static const maxPoints = 1000;

  /// Share of correct answers needed for "Lernziel erreicht".
  static const goalShare = 0.7;

  int index = 0;
  int points = 0;
  int correctCount = 0;
  int streak = 0;
  int bestStreak = 0;
  final List<bool> results = [];

  Exercise get current => questions[index];
  bool get isLast => index == questions.length - 1;
  bool get isFinished => results.length == questions.length;

  /// Records the answer to the current question. A right answer gives 500
  /// points plus up to 500 for speed, plus 100 per streak step (max 500).
  int answer({required bool correct, required Duration elapsed}) {
    var gained = 0;
    if (correct) {
      final left = (timePerQuestion - elapsed).inMilliseconds.clamp(
        0,
        timePerQuestion.inMilliseconds,
      );
      gained = 500 + (500 * left / timePerQuestion.inMilliseconds).round();
      gained += (streak * 100).clamp(0, 500);
      streak++;
      correctCount++;
      bestStreak = max(bestStreak, streak);
    } else {
      streak = 0;
    }
    points += gained;
    results.add(correct);
    return gained;
  }

  bool next() {
    if (isLast) return false;
    index++;
    return true;
  }

  bool get goalReached => correctCount >= (questions.length * goalShare).ceil();

  /// 3 stars from 90 %, 2 from 70 %, 1 from 50 %.
  int get stars {
    final share = correctCount / questions.length;
    if (share >= 0.9) return 3;
    if (share >= 0.7) return 2;
    if (share >= 0.5) return 1;
    return 0;
  }
}

/// The child's own rating of a learning goal ("Ich kann …").
enum SelfRating {
  yes('😀'),
  some('🙂'),
  no('🤔');

  const SelfRating(this.emoji);
  final String emoji;
}
