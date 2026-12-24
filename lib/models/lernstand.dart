import '../data/progress_repository.dart';
import 'letters.dart';

/// The child's own rating of an "Ich kann …" sentence in the
/// Lernstandsheft ("Das kann ich schon").
enum SelfRating {
  notYet(1, '😟'),
  almost(2, '😐'),
  canDo(3, '😊');

  const SelfRating(this.value, this.emoji);
  final int value;
  final String emoji;

  static SelfRating? fromValue(int? v) => SelfRating.values.where((r) => r.value == v).firstOrNull;
}

/// How far a letter is: shown as a coloured tile in the overview.
enum LetterStatus { notStarted, practising, done }

/// One "Ich kann …" sentence of a letter: what the app saw (stars of the
/// station) and what the child says about itself.
class Competence {
  const Competence({required this.station, required this.stars, required this.rating});

  final LetterStation station;

  /// Best stars of the station, null if it was never finished.
  final int? stars;
  final SelfRating? rating;

  bool get practised => stars != null;
}

/// The Lernstandsheft of the Buchstabenreise, built from the stored
/// station results and self-ratings.
class Lernstand {
  Lernstand(this.course, this.results, this.ratings);

  final LetterCourse course;

  /// [ProgressType.letterStation] entries by `letterId:station`.
  final Map<String, ProgressEntry> results;

  /// [ProgressType.letterSelfCheck] entries by `letterId:station`.
  final Map<String, ProgressEntry> ratings;

  List<Competence> competences(LetterUnit unit) => [
    for (final s in course.stationsOf(unit))
      Competence(
        station: s,
        stars: results[s.progressId(unit)]?.stars,
        rating: SelfRating.fromValue(ratings[s.progressId(unit)]?.stars),
      ),
  ];

  LetterStatus status(LetterUnit unit) {
    final c = competences(unit);
    final done = c.where((x) => x.practised).length;
    if (done == 0) return LetterStatus.notStarted;
    return done == c.length ? LetterStatus.done : LetterStatus.practising;
  }

  int get doneCount => course.letters.where((u) => status(u) == LetterStatus.done).length;

  /// Plain-text summary for parents and teachers.
  String summary({
    required String title,
    required String doneLabel,
    required String practisingLabel,
    required String selfLabel,
  }) {
    String letters(LetterStatus s) =>
        course.letters.where((u) => status(u) == s).map((u) => u.upper).join(', ');
    final lines = <String>[title, ''];
    final done = letters(LetterStatus.done);
    final practising = letters(LetterStatus.practising);
    if (done.isNotEmpty) lines.add('✅ $doneLabel: $done');
    if (practising.isNotEmpty) lines.add('🔸 $practisingLabel: $practising');
    final rated = [
      for (final u in course.letters)
        if (competences(u).any((c) => c.rating != null))
          '${u.upper} ${competences(u).map((c) => c.rating?.emoji ?? '·').join()}',
    ];
    if (rated.isNotEmpty) lines.addAll(['', '$selfLabel:', ...rated]);
    return lines.join('\n');
  }
}
