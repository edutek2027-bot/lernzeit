import 'dart:math';

import '../content/question_bank.dart' show QuestionBank;
import 'curriculum.dart';

/// Rules of a round of Übungen, independent of the UI so they can be
/// tested: one exercise after the other, each answered once, then stars.
class ExerciseSession {
  ExerciseSession(List<Exercise> exercises, {Random? random})
    : assert(exercises.isNotEmpty),
      exercises = List.unmodifiable(exercises),
      _random = random ?? Random();

  final List<Exercise> exercises;
  final Random _random;
  final Map<String, bool> _answers = {};
  final Map<String, List<int>> _optionOrders = {};

  /// Display order of a multiple-choice exercise's options (indices into
  /// `options`), shuffled once per session so the right answer is not always
  /// in the same place.
  List<int> optionOrder(MultipleChoiceExercise e) => _optionOrders.putIfAbsent(e.id, () {
    final order = List<int>.generate(e.options.length, (i) => i)..shuffle(_random);
    return List.unmodifiable(order);
  });
  int _index = 0;

  int get index => _index;
  int get total => exercises.length;
  Exercise get current => exercises[_index];
  bool get isLast => _index == exercises.length - 1;

  /// The current exercise has been answered.
  bool get answered => _answers.containsKey(current.id);
  bool get isFinished => _answers.length == exercises.length;

  int get correctCount => _answers.values.where((v) => v).length;

  /// Exercises answered wrong, for "practise mistakes".
  List<Exercise> get mistakes => [
    for (final e in exercises)
      if (_answers[e.id] == false) e,
  ];

  /// Same thresholds as the quizzes: 90 % → 3, 70 % → 2, 50 % → 1 star.
  int get stars => QuestionBank.starsFor(correctCount, total);

  /// Records the answer to the current exercise (only the first one counts).
  void answer(bool correct) => _answers.putIfAbsent(current.id, () => correct);

  bool? resultOf(Exercise e) => _answers[e.id];

  /// Moves to the next exercise; false at the end.
  bool next() {
    if (isLast) return false;
    _index++;
    return true;
  }
}

/// What happened when tapping in a matching exercise.
enum MatchResult { selected, matched, wrong, ignored }

/// Rules of a matching exercise: tap an item on the left, then its partner
/// on the right. Right items are shuffled. The exercise counts as correct
/// when it was solved without a wrong pairing.
class MatchingState {
  MatchingState(this.exercise, {Random? random})
    : rightOrder = _shuffled(exercise.pairs.length, random ?? Random());

  final MatchingExercise exercise;

  /// rightOrder[i] = index of the pair shown in right slot i.
  final List<int> rightOrder;
  final Set<int> matched = {};
  int? selectedLeft;
  int mistakes = 0;

  static List<int> _shuffled(int n, Random random) {
    final order = List<int>.generate(n, (i) => i);
    // Avoid showing the solution in order (when there is more than one pair).
    do {
      order.shuffle(random);
    } while (n > 1 && List.generate(n, (i) => i).every((i) => order[i] == i));
    return order;
  }

  bool get isComplete => matched.length == exercise.pairs.length;
  bool get solvedWithoutMistakes => isComplete && mistakes == 0;

  MatchResult tapLeft(int pair) {
    if (matched.contains(pair)) return MatchResult.ignored;
    selectedLeft = pair;
    return MatchResult.selected;
  }

  MatchResult tapRight(int slot) {
    final left = selectedLeft;
    final pair = rightOrder[slot];
    if (left == null || matched.contains(pair)) return MatchResult.ignored;
    selectedLeft = null;
    if (pair == left) {
      matched.add(pair);
      return MatchResult.matched;
    }
    mistakes++;
    return MatchResult.wrong;
  }
}
