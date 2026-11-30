import 'dart:math';

import '../models/question.dart';

/// A generated arithmetic task before it is turned into a [Question].
class MathTask {
  const MathTask(this.a, this.op, this.b, this.result);

  final int a;
  final String op; // '+', '−', '×', '÷'
  final int b;
  final int result;

  String get expression => '$a $op $b = ?';
}

/// Generates age-appropriate arithmetic tasks for six difficulty levels.
class MathGenerator {
  MathGenerator(this._rng);

  final Random _rng;

  static const questionsPerRound = 10;

  int _between(int min, int max) => min + _rng.nextInt(max - min + 1);

  MathTask task(int level) {
    switch (level) {
      case 1: // addition, sum ≤ 10
        final a = _between(0, 9);
        final b = _between(1, 10 - a);
        return MathTask(a, '+', b, a + b);
      case 2: // subtraction within 10
        final a = _between(1, 10);
        final b = _between(0, a);
        return MathTask(a, '−', b, a - b);
      case 3: // plus / minus within 20
        if (_rng.nextBool()) {
          final a = _between(2, 18);
          final b = _between(1, 20 - a);
          return MathTask(a, '+', b, a + b);
        }
        final a = _between(5, 20);
        final b = _between(1, a);
        return MathTask(a, '−', b, a - b);
      case 4: // plus / minus within 100
        if (_rng.nextBool()) {
          final a = _between(10, 90);
          final b = _between(1, 100 - a);
          return MathTask(a, '+', b, a + b);
        }
        final a = _between(20, 100);
        final b = _between(1, a);
        return MathTask(a, '−', b, a - b);
      case 5: // times tables 1–10
        final a = _between(1, 10);
        final b = _between(1, 10);
        return MathTask(a, '×', b, a * b);
      case 6: // exact division, the inverse of the times tables
        final b = _between(1, 10);
        final result = _between(1, 10);
        return MathTask(b * result, '÷', b, result);
      default:
        throw ArgumentError.value(level, 'level', 'must be 1–6');
    }
  }

  /// Builds four unique, non-negative answer options around [correct],
  /// returning the options and the index of the correct one.
  (List<int>, int) options(int correct) {
    final set = <int>{correct};
    var spread = 3;
    var attempts = 0;
    while (set.length < 4) {
      final candidate = correct + _between(-spread, spread);
      if (candidate >= 0) set.add(candidate);
      if (++attempts % 10 == 0) spread++;
    }
    final list = set.toList()..shuffle(_rng);
    return (list, list.indexOf(correct));
  }

  /// A small picture for the first level so pre-readers can count apples.
  String? _picture(MathTask t) {
    if (t.op != '+' || t.result > 10) return null;
    final left = '🍎' * t.a;
    final right = '🍎' * t.b;
    if (t.a == 0) return right;
    return '$left ➕ $right';
  }

  List<Question> round(int level, {required String prompt}) {
    final seen = <String>{};
    final questions = <Question>[];
    var guard = 0;
    while (questions.length < questionsPerRound) {
      final t = task(level);
      // Avoid repeating the same task within one round when possible.
      if (!seen.add(t.expression) && guard++ < 50) continue;
      final (opts, correct) = options(t.result);
      final picture = level == 1 ? _picture(t) : null;
      questions.add(
        Question(
          prompt: prompt,
          visual: picture == null ? t.expression : '$picture\n${t.expression}',
          options: opts.map((e) => '$e').toList(),
          correctIndex: correct,
        ),
      );
    }
    return questions;
  }
}
