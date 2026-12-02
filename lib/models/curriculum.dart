import 'package:flutter/foundation.dart';

import 'lang_text.dart';
import 'school_grade.dart';
import 'story.dart' show ContentFormatException, StorySource;

// ===========================================================================
// Shared helpers
// ===========================================================================

final _idPattern = RegExp(r'^[a-z0-9-]{1,80}$');

String _id(Object? v, String what) {
  if (v is! String || !_idPattern.hasMatch(v)) {
    throw ContentFormatException('$what id "$v" may only use a-z, 0-9 and -');
  }
  return v;
}

String? _https(Object? v, {Set<String>? extensions}) {
  if (v == null || (v is String && v.isEmpty)) return null;
  final uri = v is String ? Uri.tryParse(v) : null;
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
    throw ContentFormatException('media URLs must use https: $v');
  }
  if (extensions != null) {
    final ext = uri.path.split('.').last.toLowerCase();
    if (!extensions.contains(ext)) {
      throw ContentFormatException('unsupported file type .$ext: $v');
    }
  }
  return v as String;
}

DateTime _date(Object? v, String field) {
  final d = v is String ? DateTime.tryParse(v) : null;
  if (d == null || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(v as String)) {
    throw ContentFormatException('"$field" must be a date like 2026-09-07');
  }
  return DateTime(d.year, d.month, d.day);
}

String _ymd(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Parses a list, skipping entries whose `type` this app version does not
/// know yet (so new content types never break older apps). Entries of a
/// known type that are invalid are an error.
List<T> _typedList<T>(
  Object? json,
  String field,
  T? Function(Map<String, Object?> json) parse, {
  int max = 60,
}) {
  if (json == null) return const [];
  if (json is! List) throw ContentFormatException('"$field" must be a list');
  if (json.length > max) throw ContentFormatException('"$field" has too many entries');
  final result = <T>[];
  for (final e in json) {
    if (e is! Map) throw ContentFormatException('"$field" entries must be objects');
    final item = parse(e.cast<String, Object?>());
    if (item == null) {
      debugPrint('Skipping $field entry of unknown type "${e['type']}"');
    } else {
      result.add(item);
    }
  }
  final ids = <String>{};
  for (final item in result) {
    final id = (item as dynamic).id as String;
    if (!ids.add(id)) throw ContentFormatException('duplicate id "$id" in $field');
  }
  return result;
}

// ===========================================================================
// Course (Fach + Schulstufe + Schuljahr)
// ===========================================================================

/// Where a course's content comes from in the Austrian curriculum.
@immutable
class CurriculumRef {
  const CurriculumRef({required this.country, required this.title, this.url});

  /// ISO country code, e.g. "AT".
  final String country;

  /// e.g. "Lehrplan für den Islamischen Religionsunterricht an Volksschulen".
  final LangText title;
  final String? url;

  Map<String, Object?> toJson() => {
    'country': country,
    'title': title.toJson(),
    if (url != null) 'url': url,
  };

  factory CurriculumRef.fromJson(Object? json) {
    if (json is! Map) throw ContentFormatException('"curriculum" must be an object');
    final country = json['country'];
    if (country is! String || !RegExp(r'^[A-Z]{2}$').hasMatch(country)) {
      throw ContentFormatException('curriculum country must be like "AT"');
    }
    return CurriculumRef(
      country: country,
      title: LangText.fromJson(json['title'], field: 'curriculum.title', maxLength: 200),
      url: _https(json['url']),
    );
  }
}

/// A school break (Ferien); weeks entirely inside a break are not counted.
@immutable
class SchoolBreak {
  const SchoolBreak({required this.from, required this.to, required this.label});

  final DateTime from;
  final DateTime to;
  final LangText label;

  bool contains(DateTime day) => !day.isBefore(from) && !day.isAfter(to);

  Map<String, Object?> toJson() => {'from': _ymd(from), 'to': _ymd(to), 'label': label.toJson()};

  factory SchoolBreak.fromJson(Object? json) {
    if (json is! Map) throw ContentFormatException('break must be an object');
    final from = _date(json['from'], 'break.from');
    final to = _date(json['to'], 'break.to');
    if (to.isBefore(from)) throw ContentFormatException('break ends before it starts');
    return SchoolBreak(
      from: from,
      to: to,
      label: LangText.fromJson(json['label'], field: 'break.label', maxLength: 80),
    );
  }
}

/// School-year calendar used to find the current Schulwoche.
///
/// Week 1 starts on [startDate] (a Monday). Each following Monday starts the
/// next school week, except weeks whose school days (Mon–Fri) all fall into
/// a break.
@immutable
class SchoolCalendar {
  const SchoolCalendar({required this.startDate, required this.endDate, this.breaks = const []});

  final DateTime startDate;
  final DateTime endDate;
  final List<SchoolBreak> breaks;

  static DateTime _monday(DateTime d) {
    final day = DateTime(d.year, d.month, d.day);
    return day.subtract(Duration(days: day.weekday - DateTime.monday));
  }

  bool _isBreakWeek(DateTime monday) {
    for (var i = 0; i < 5; i++) {
      final day = monday.add(Duration(days: i));
      if (!breaks.any((b) => b.contains(day))) return false;
    }
    return true;
  }

  /// The break covering [day], if any.
  SchoolBreak? breakOn(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return breaks.where((b) => b.contains(d)).firstOrNull;
  }

  /// Schulwoche for [today]: 0 before the school year, null after it, else
  /// 1…n. During a break the last school week before it is returned.
  int? schoolWeekOn(DateTime today) {
    final day = DateTime(today.year, today.month, today.day);
    if (day.isBefore(startDate)) return 0;
    if (day.isAfter(endDate)) return null;
    var week = 0;
    for (
      var monday = _monday(startDate);
      !monday.isAfter(day);
      monday = monday.add(const Duration(days: 7))
    ) {
      if (!_isBreakWeek(monday)) week++;
    }
    return week;
  }

  /// Monday of school week [week], or null if the year is shorter.
  DateTime? mondayOfWeek(int week) {
    var count = 0;
    for (
      var monday = _monday(startDate);
      !monday.isAfter(endDate);
      monday = monday.add(const Duration(days: 7))
    ) {
      if (_isBreakWeek(monday)) continue;
      if (++count == week) return monday;
    }
    return null;
  }

  Map<String, Object?> toJson() => {
    'startDate': _ymd(startDate),
    'endDate': _ymd(endDate),
    'breaks': [for (final b in breaks) b.toJson()],
  };

  factory SchoolCalendar.fromJson(Object? json) {
    if (json is! Map) throw ContentFormatException('"calendar" must be an object');
    final start = _date(json['startDate'], 'calendar.startDate');
    final end = _date(json['endDate'], 'calendar.endDate');
    if (!end.isAfter(start)) throw ContentFormatException('calendar ends before it starts');
    final rawBreaks = json['breaks'] is List ? json['breaks'] as List : const [];
    return SchoolCalendar(
      startDate: start,
      endDate: end,
      breaks: [for (final b in rawBreaks) SchoolBreak.fromJson(b)],
    );
  }
}

/// One subject for one grade in one school year, following a curriculum,
/// e.g. "Islamische Religion · VS 2 · 2026/27".
///
/// The weekly topics live in separate [WeekTopic] items (one per week), so
/// the founder can publish or fix a single week.
@immutable
class Course {
  const Course({
    required this.id,
    required this.version,
    required this.subject,
    required this.grade,
    required this.schoolYear,
    required this.title,
    required this.curriculum,
    required this.calendar,
    this.subjectTitle,
    this.denomination,
    this.emoji = '📘',
    this.source = StorySource.bundled,
  });

  final String id;
  final int version;

  /// Subject key: "religion" first; "deutsch", "mathematik", "sachunterricht"…
  /// can follow without app changes.
  final String subject;

  /// Display name of the subject (e.g. "Religion").
  final LangText? subjectTitle;

  /// For Religion: the confession of the class, e.g. "islam", "katholisch".
  final String? denomination;
  final SchoolGrade grade;

  /// e.g. "2026/27".
  final String schoolYear;
  final LangText title;
  final CurriculumRef curriculum;
  final SchoolCalendar calendar;
  final String emoji;
  final StorySource source;

  Map<String, Object?> toJson() => {
    'id': id,
    'version': version,
    'subject': subject,
    if (subjectTitle != null) 'subjectTitle': subjectTitle!.toJson(),
    if (denomination != null) 'denomination': denomination,
    'grade': grade.name,
    'schoolYear': schoolYear,
    'title': title.toJson(),
    'emoji': emoji,
    'curriculum': curriculum.toJson(),
    'calendar': calendar.toJson(),
  };

  factory Course.fromJson(Object? json, {StorySource source = StorySource.bundled}) {
    if (json is! Map) throw ContentFormatException('course must be an object');
    final id = _id(json['id'], 'course');
    final subject = json['subject'];
    if (subject is! String || !RegExp(r'^[a-z_]{2,30}$').hasMatch(subject)) {
      throw ContentFormatException('course $id needs a subject key like "religion"');
    }
    final grade = SchoolGrade.byName(json['grade']);
    if (grade == null) throw ContentFormatException('course $id: unknown grade "${json['grade']}"');
    final year = json['schoolYear'];
    if (year is! String || !RegExp(r'^\d{4}/\d{2}$').hasMatch(year)) {
      throw ContentFormatException('course $id: schoolYear must look like "2026/27"');
    }
    final denomination = json['denomination'];
    return Course(
      id: id,
      version: json['version'] is int ? json['version'] as int : 1,
      subject: subject,
      subjectTitle: LangText.optional(json['subjectTitle'], field: 'subjectTitle', maxLength: 60),
      denomination: denomination is String ? denomination : null,
      grade: grade,
      schoolYear: year,
      title: LangText.fromJson(json['title'], field: 'title', maxLength: 120),
      curriculum: CurriculumRef.fromJson(json['curriculum']),
      calendar: SchoolCalendar.fromJson(json['calendar']),
      emoji: json['emoji'] is String ? json['emoji'] as String : '📘',
      source: source,
    );
  }
}

// ===========================================================================
// Wochenthema (one school week of a course)
// ===========================================================================

/// The weekly topic of a course: what is learned in Schulwoche [week].
@immutable
class WeekTopic {
  const WeekTopic({
    required this.id,
    required this.version,
    required this.courseId,
    required this.week,
    required this.title,
    this.summary,
    this.emoji = '📗',
    this.lehrplanArea,
    this.goals = const [],
    this.materials = const [],
    this.exercises = const [],
    this.quiz = const [],
    this.shorts = const [],
    this.source = StorySource.bundled,
  });

  static const maxWeek = 45;

  final String id;
  final int version;
  final String courseId;

  /// Schulwoche 1…[maxWeek].
  final int week;

  /// Wochenthema, e.g. "Allah hat alles erschaffen".
  final LangText title;
  final LangText? summary;
  final String emoji;

  /// Curriculum area (Kompetenzbereich) this week belongs to.
  final LangText? lehrplanArea;

  /// Learning goals ("Ich kann …").
  final List<LangText> goals;
  final List<LearningMaterial> materials;
  final List<Exercise> exercises;

  /// Questions for the quiz game at the end of the week (optional; the app
  /// builds a quiz from the Übungen and concepts when this is empty).
  final List<Exercise> quiz;

  /// Optional short videos; everything else works without them.
  final List<ShortVideo> shorts;
  final StorySource source;

  Map<String, Object?> toJson() => {
    'id': id,
    'version': version,
    'courseId': courseId,
    'week': week,
    'title': title.toJson(),
    if (summary != null) 'summary': summary!.toJson(),
    'emoji': emoji,
    if (lehrplanArea != null) 'lehrplanArea': lehrplanArea!.toJson(),
    'goals': [for (final g in goals) g.toJson()],
    'materials': [for (final m in materials) m.toJson()],
    'exercises': [for (final e in exercises) e.toJson()],
    if (quiz.isNotEmpty) 'quiz': [for (final e in quiz) e.toJson()],
    'shorts': [for (final s in shorts) s.toJson()],
  };

  factory WeekTopic.fromJson(Object? json, {StorySource source = StorySource.bundled}) {
    if (json is! Map) throw ContentFormatException('week must be an object');
    final id = _id(json['id'], 'week');
    final week = json['week'];
    if (week is! int || week < 1 || week > maxWeek) {
      throw ContentFormatException('week $id: "week" must be 1–$maxWeek');
    }
    final goals = json['goals'] is List ? json['goals'] as List : const [];
    if (goals.length > 10) throw ContentFormatException('week $id: too many goals');
    return WeekTopic(
      id: id,
      version: json['version'] is int ? json['version'] as int : 1,
      courseId: _id(json['courseId'], 'course'),
      week: week,
      title: LangText.fromJson(json['title'], field: 'title', maxLength: 120),
      summary: LangText.optional(json['summary'], field: 'summary', maxLength: 400),
      emoji: json['emoji'] is String ? json['emoji'] as String : '📗',
      lehrplanArea: LangText.optional(json['lehrplanArea'], field: 'lehrplanArea', maxLength: 200),
      goals: [for (final g in goals) LangText.fromJson(g, field: 'goals', maxLength: 200)],
      materials: _typedList(json['materials'], 'materials', LearningMaterial.fromJson),
      exercises: _typedList(json['exercises'], 'exercises', Exercise.fromJson, max: 80),
      quiz: _typedList(json['quiz'], 'quiz', Exercise.fromJson, max: 40),
      shorts: _typedList(json['shorts'], 'shorts', ShortVideo.fromJson, max: 10),
      source: source,
    );
  }
}

// ===========================================================================
// Lernmaterial
// ===========================================================================

/// Something to read, listen to or play to learn the weekly topic.
sealed class LearningMaterial {
  const LearningMaterial(this.id);

  final String id;

  Map<String, Object?> toJson();

  /// Returns null for material types this app does not know yet.
  static LearningMaterial? fromJson(Map<String, Object?> json) {
    final id = _id(json['id'], 'material');
    return switch (json['type']) {
      'text' => ReadingText(
        id: id,
        title: LangText.fromJson(json['title'], field: 'title', maxLength: 120),
        paragraphs: _paragraphs(json['paragraphs'], id),
      ),
      'concept' => Concept(
        id: id,
        term: LangText.fromJson(json['term'], field: 'term', maxLength: 80),
        explanation: LangText.fromJson(json['explanation'], field: 'explanation', maxLength: 600),
        emoji: json['emoji'] is String ? json['emoji'] as String : null,
      ),
      'story' => StoryLink(id: id, storyId: _id(json['storyId'], 'story')),
      'memory' => MemoryLink(id: id, packId: _id(json['packId'], 'word pack')),
      'info' => TeacherInfo(
        id: id,
        title: LangText.optional(json['title'], field: 'title', maxLength: 120),
        body: LangText.fromJson(json['body'], field: 'body', maxLength: 1500),
        emoji: json['emoji'] is String ? json['emoji'] as String : null,
      ),
      'link' => ResearchLink(
        id: id,
        title: LangText.fromJson(json['title'], field: 'title', maxLength: 120),
        url: _https(json['url']) ?? (throw ContentFormatException('link $id needs an https "url"')),
        task: LangText.optional(json['task'], field: 'task', maxLength: 400),
        emoji: json['emoji'] is String ? json['emoji'] as String : null,
      ),
      'worksheet' => Worksheet(
        id: id,
        title: LangText.fromJson(json['title'], field: 'title', maxLength: 120),
        intro: LangText.optional(json['intro'], field: 'intro', maxLength: 600),
        tasks: _tasks(json['tasks'], id),
        pdfUrl: _https(json['pdfUrl'], extensions: const {'pdf'}),
      ),
      _ => null,
    };
  }
}

List<LangText> _paragraphs(Object? json, String id) {
  final list = json is List ? json : const [];
  if (list.isEmpty || list.length > 30) {
    throw ContentFormatException('text $id needs 1–30 paragraphs');
  }
  return [for (final p in list) LangText.fromJson(p, field: 'paragraphs', maxLength: 1200)];
}

List<LangText> _tasks(Object? json, String id) {
  final list = json is List ? json : const [];
  if (list.isEmpty || list.length > 20) {
    throw ContentFormatException('worksheet $id needs 1–20 tasks');
  }
  return [for (final t in list) LangText.fromJson(t, field: 'tasks', maxLength: 400)];
}

/// A short reading text (Lesetext), read aloud on request.
final class ReadingText extends LearningMaterial {
  const ReadingText({required String id, required this.title, required this.paragraphs})
    : super(id);

  final LangText title;
  final List<LangText> paragraphs;

  @override
  Map<String, Object?> toJson() => {
    'id': id,
    'type': 'text',
    'title': title.toJson(),
    'paragraphs': [for (final p in paragraphs) p.toJson()],
  };
}

/// A key term with a child-friendly explanation (Begriff).
final class Concept extends LearningMaterial {
  const Concept({required String id, required this.term, required this.explanation, this.emoji})
    : super(id);

  final LangText term;
  final LangText explanation;
  final String? emoji;

  @override
  Map<String, Object?> toJson() => {
    'id': id,
    'type': 'concept',
    'term': term.toJson(),
    'explanation': explanation.toJson(),
    if (emoji != null) 'emoji': emoji,
  };
}

/// Opens an existing audio story (e.g. a prophet story).
final class StoryLink extends LearningMaterial {
  const StoryLink({required String id, required this.storyId}) : super(id);

  final String storyId;

  @override
  Map<String, Object?> toJson() => {'id': id, 'type': 'story', 'storyId': storyId};
}

/// Opens an existing memory word pack.
final class MemoryLink extends LearningMaterial {
  const MemoryLink({required String id, required this.packId}) : super(id);

  final String packId;

  @override
  Map<String, Object?> toJson() => {'id': id, 'type': 'memory', 'packId': packId};
}

/// Information from the teacher (founder) for this week, shown directly on
/// the week page – e.g. background, a tip or what to bring to class.
final class TeacherInfo extends LearningMaterial {
  const TeacherInfo({required String id, this.title, required this.body, this.emoji}) : super(id);

  final LangText? title;
  final LangText body;
  final String? emoji;

  @override
  Map<String, Object?> toJson() => {
    'id': id,
    'type': 'info',
    if (title != null) 'title': title!.toJson(),
    'body': body.toJson(),
    if (emoji != null) 'emoji': emoji,
  };
}

/// A web page for the children to research the topic (Recherche-Auftrag).
/// Only https; opened in the browser after a confirmation.
final class ResearchLink extends LearningMaterial {
  const ResearchLink({
    required String id,
    required this.title,
    required this.url,
    this.task,
    this.emoji,
  }) : super(id);

  final LangText title;
  final String url;

  /// What to find out on the page, e.g. "Finde drei …".
  final LangText? task;
  final String? emoji;

  @override
  Map<String, Object?> toJson() => {
    'id': id,
    'type': 'link',
    'title': title.toJson(),
    'url': url,
    if (task != null) 'task': task!.toJson(),
    if (emoji != null) 'emoji': emoji,
  };
}

/// An Arbeitsblatt: numbered tasks to answer in writing, optionally with a
/// printable PDF.
final class Worksheet extends LearningMaterial {
  const Worksheet({
    required String id,
    required this.title,
    this.intro,
    required this.tasks,
    this.pdfUrl,
  }) : super(id);

  final LangText title;
  final LangText? intro;
  final List<LangText> tasks;
  final String? pdfUrl;

  @override
  Map<String, Object?> toJson() => {
    'id': id,
    'type': 'worksheet',
    'title': title.toJson(),
    if (intro != null) 'intro': intro!.toJson(),
    'tasks': [for (final t in tasks) t.toJson()],
    if (pdfUrl != null) 'pdfUrl': pdfUrl,
  };
}

// ===========================================================================
// Übungen
// ===========================================================================

/// An interactive exercise with immediate feedback.
sealed class Exercise {
  const Exercise(this.id, {this.explanation});

  final String id;

  /// Shown after answering (why the answer is right).
  final LangText? explanation;

  Map<String, Object?> toJson();

  Map<String, Object?> _base(String type) => {
    'id': id,
    'type': type,
    if (explanation != null) 'explanation': explanation!.toJson(),
  };

  /// Returns null for exercise types this app does not know yet.
  static Exercise? fromJson(Map<String, Object?> json) {
    final id = _id(json['id'], 'exercise');
    final explanation = LangText.optional(json['explanation'], field: 'explanation');
    switch (json['type']) {
      case 'multipleChoice':
        final options = json['options'] is List ? json['options'] as List : const [];
        if (options.length < 2 || options.length > 6) {
          throw ContentFormatException('exercise $id needs 2–6 options');
        }
        final correct = json['correct'];
        if (correct is! int || correct < 0 || correct >= options.length) {
          throw ContentFormatException('exercise $id: "correct" must be an option index');
        }
        return MultipleChoiceExercise(
          id: id,
          prompt: LangText.fromJson(json['prompt'], field: 'prompt', maxLength: 300),
          options: [
            for (final o in options) LangText.fromJson(o, field: 'options', maxLength: 160),
          ],
          correct: correct,
          explanation: explanation,
        );
      case 'trueFalse':
        final correct = json['correct'];
        if (correct is! bool) {
          throw ContentFormatException('exercise $id: "correct" must be true/false');
        }
        return TrueFalseExercise(
          id: id,
          statement: LangText.fromJson(json['statement'], field: 'statement', maxLength: 300),
          correct: correct,
          explanation: explanation,
        );
      case 'matching':
        final pairs = json['pairs'] is List ? json['pairs'] as List : const [];
        if (pairs.length < 2 || pairs.length > 8) {
          throw ContentFormatException('exercise $id needs 2–8 pairs');
        }
        return MatchingExercise(
          id: id,
          prompt: LangText.fromJson(json['prompt'], field: 'prompt', maxLength: 300),
          pairs: [
            for (final p in pairs)
              if (p is Map)
                MatchPair(
                  left: LangText.fromJson(p['left'], field: 'pairs.left', maxLength: 100),
                  right: LangText.fromJson(p['right'], field: 'pairs.right', maxLength: 100),
                )
              else
                throw ContentFormatException('exercise $id: pairs must be objects'),
          ],
          explanation: explanation,
        );
      default:
        return null;
    }
  }
}

final class MultipleChoiceExercise extends Exercise {
  const MultipleChoiceExercise({
    required String id,
    required this.prompt,
    required this.options,
    required this.correct,
    super.explanation,
  }) : super(id);

  final LangText prompt;
  final List<LangText> options;

  /// Index of the right option.
  final int correct;

  @override
  Map<String, Object?> toJson() => {
    ..._base('multipleChoice'),
    'prompt': prompt.toJson(),
    'options': [for (final o in options) o.toJson()],
    'correct': correct,
  };
}

final class TrueFalseExercise extends Exercise {
  const TrueFalseExercise({
    required String id,
    required this.statement,
    required this.correct,
    super.explanation,
  }) : super(id);

  final LangText statement;
  final bool correct;

  @override
  Map<String, Object?> toJson() => {
    ..._base('trueFalse'),
    'statement': statement.toJson(),
    'correct': correct,
  };
}

@immutable
class MatchPair {
  const MatchPair({required this.left, required this.right});

  final LangText left;
  final LangText right;

  Map<String, Object?> toJson() => {'left': left.toJson(), 'right': right.toJson()};
}

/// Match each left item with its right item (shuffled in the UI).
final class MatchingExercise extends Exercise {
  const MatchingExercise({
    required String id,
    required this.prompt,
    required this.pairs,
    super.explanation,
  }) : super(id);

  final LangText prompt;
  final List<MatchPair> pairs;

  @override
  Map<String, Object?> toJson() => {
    ..._base('matching'),
    'prompt': prompt.toJson(),
    'pairs': [for (final p in pairs) p.toJson()],
  };
}

// ===========================================================================
// Shorts
// ===========================================================================

/// An optional short video. Only direct HTTPS video files are allowed (no
/// third-party players or trackers); without internet the week still works.
@immutable
class ShortVideo {
  const ShortVideo({
    required this.id,
    required this.title,
    required this.url,
    this.durationSeconds,
    this.posterEmoji = '🎬',
  });

  static const videoExtensions = {'mp4', 'm4v', 'webm', 'mov'};
  static const maxSeconds = 180;

  final String id;
  final LangText title;
  final String url;
  final int? durationSeconds;
  final String posterEmoji;

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title.toJson(),
    'url': url,
    if (durationSeconds != null) 'durationSeconds': durationSeconds,
    'posterEmoji': posterEmoji,
  };

  static ShortVideo fromJson(Map<String, Object?> json) {
    final id = _id(json['id'], 'short');
    final seconds = json['durationSeconds'];
    if (seconds != null && (seconds is! int || seconds < 1 || seconds > maxSeconds)) {
      throw ContentFormatException('short $id: duration must be 1–$maxSeconds seconds');
    }
    return ShortVideo(
      id: id,
      title: LangText.fromJson(json['title'], field: 'title', maxLength: 120),
      url:
          _https(json['url'], extensions: videoExtensions) ??
          (throw ContentFormatException('short $id needs a video url')),
      durationSeconds: seconds as int?,
      posterEmoji: json['posterEmoji'] is String ? json['posterEmoji'] as String : '🎬',
    );
  }
}
