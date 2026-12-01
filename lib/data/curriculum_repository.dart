import '../models/curriculum.dart';
import '../models/school_grade.dart';
import '../models/story.dart' show StorySource;
import 'content_bundle.dart';
import 'content_repository.dart';
import 'database.dart';

/// Courses (subject × grade × school year), bundled and published.
class CourseRepository extends ContentRepository<Course> {
  CourseRepository(AppDatabase database, {ContentBundle? bundle})
    : super(database, bundle ?? ContentBundle(), table: 'courses', section: 'courses');

  @override
  Course parse(Object? json, StorySource source) => Course.fromJson(json, source: source);
  @override
  String idOf(Course item) => item.id;
  @override
  int versionOf(Course item) => item.version;
  @override
  Map<String, Object?> toJson(Course item) => item.toJson();
  @override
  Map<String, Object?> extraColumns(Course? item) => {
    'subject': item?.subject ?? '',
    'grade': item?.grade.name ?? '',
    'school_year': item?.schoolYear ?? '',
  };

  /// Courses for a grade (and subject), newest school year first.
  Future<List<Course>> courses({SchoolGrade? grade, String? subject}) async {
    final list = [
      for (final c in await allItems())
        if ((grade == null || c.grade == grade) && (subject == null || c.subject == subject)) c,
    ]..sort((a, b) => b.schoolYear.compareTo(a.schoolYear));
    return list;
  }

  Future<Course?> byId(String id) async => (await allItems()).where((c) => c.id == id).firstOrNull;
}

/// Weekly topics (Wochenthemen) of courses, bundled and published.
class WeekTopicRepository extends ContentRepository<WeekTopic> {
  WeekTopicRepository(AppDatabase database, {ContentBundle? bundle})
    : super(database, bundle ?? ContentBundle(), table: 'week_topics', section: 'weeks');

  @override
  WeekTopic parse(Object? json, StorySource source) => WeekTopic.fromJson(json, source: source);
  @override
  String idOf(WeekTopic item) => item.id;
  @override
  int versionOf(WeekTopic item) => item.version;
  @override
  Map<String, Object?> toJson(WeekTopic item) => item.toJson();
  @override
  Map<String, Object?> extraColumns(WeekTopic? item) => {
    'course_id': item?.courseId ?? '',
    'week': item?.week ?? 0,
  };

  /// All weeks of a course, ordered by Schulwoche.
  Future<List<WeekTopic>> weeksOf(String courseId) async => [
    for (final w in await allItems())
      if (w.courseId == courseId) w,
  ]..sort((a, b) => a.week.compareTo(b.week));

  /// The topic of [week] in a course (if the founder published one).
  Future<WeekTopic?> weekOf(String courseId, int week) async =>
      (await weeksOf(courseId)).where((w) => w.week == week).firstOrNull;

  /// Search across a course's topics (title, summary, concepts), for
  /// finding material by topic instead of by week.
  Future<List<WeekTopic>> search(String courseId, String query, {String language = 'de'}) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return weeksOf(courseId);
    bool hit(String? s) => s != null && s.toLowerCase().contains(q);
    return [
      for (final w in await weeksOf(courseId))
        if (hit(w.title.resolve(language)) ||
            hit(w.title.de) ||
            hit(w.summary?.resolve(language)) ||
            w.materials.whereType<Concept>().any(
              (c) => hit(c.term.resolve(language)) || hit(c.term.de),
            ))
          w,
    ];
  }
}
