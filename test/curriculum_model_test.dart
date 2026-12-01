import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/data/curriculum_repository.dart';
import 'package:lernzeit/data/database.dart';
import 'package:lernzeit/models/curriculum.dart';
import 'package:lernzeit/models/lang_text.dart';
import 'package:lernzeit/models/profile.dart';
import 'package:lernzeit/models/school_grade.dart';
import 'package:lernzeit/models/story.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'helpers.dart';

Map<String, Object?> courseJson({String id = 'religion-islam-vs2-2026-27'}) => {
  'id': id,
  'version': 1,
  'subject': 'religion',
  'subjectTitle': {'de': 'Religion', 'tr': 'Din Dersi'},
  'denomination': 'islam',
  'grade': 'vs2',
  'schoolYear': '2026/27',
  'title': {'de': 'Islamische Religion · VS 2', 'tr': 'İslam Din Dersi · İlkokul 2'},
  'emoji': '🌙',
  'curriculum': {
    'country': 'AT',
    'title': {'de': 'Lehrplan für den Islamischen Religionsunterricht an Volksschulen'},
  },
  'calendar': {
    'startDate': '2026-09-07',
    'endDate': '2027-07-02',
    'breaks': [
      {
        'from': '2026-10-26',
        'to': '2026-11-02',
        'label': {'de': 'Herbstferien'},
      },
      {
        'from': '2026-12-24',
        'to': '2027-01-06',
        'label': {'de': 'Weihnachtsferien'},
      },
    ],
  },
};

Map<String, Object?> weekJson({
  String id = 'religion-islam-vs2-w01',
  int week = 1,
  String courseId = 'religion-islam-vs2-2026-27',
}) => {
  'id': id,
  'version': 1,
  'courseId': courseId,
  'week': week,
  'title': {'de': 'Allah hat alles erschaffen', 'tr': 'Allah her şeyi yarattı'},
  'summary': {'de': 'Wir staunen über die Schöpfung.'},
  'emoji': '🌍',
  'lehrplanArea': {'de': 'Glaube und Gottesbild'},
  'goals': [
    {'de': 'Ich kann Dinge nennen, die Allah erschaffen hat.'},
  ],
  'materials': [
    {
      'id': 'lesetext',
      'type': 'text',
      'title': {'de': 'Die Schöpfung'},
      'paragraphs': [
        {'de': 'Allah hat die Sonne, den Mond und die Sterne erschaffen.', 'tr': 'Allah güneşi…'},
      ],
    },
    {
      'id': 'begriff-schoepfer',
      'type': 'concept',
      'term': {'de': 'der Schöpfer', 'tr': 'Yaratıcı'},
      'explanation': {'de': 'Der Schöpfer ist der, der alles gemacht hat.'},
      'emoji': '✨',
    },
    {'id': 'kissa', 'type': 'story', 'storyId': 'tr-kissa-adem-ilkokul'},
    {'id': 'tiere', 'type': 'memory', 'packId': 'animals'},
    {'id': 'neu', 'type': 'augmentedReality', 'model': 'x'}, // unknown: skipped
  ],
  'exercises': [
    {
      'id': 'mc1',
      'type': 'multipleChoice',
      'prompt': {'de': 'Wer hat die Sonne erschaffen?'},
      'options': [
        {'de': 'Allah'},
        {'de': 'Die Menschen'},
      ],
      'correct': 0,
      'explanation': {'de': 'Allah hat alles erschaffen.'},
    },
    {
      'id': 'tf1',
      'type': 'trueFalse',
      'statement': {'de': 'Menschen haben den Mond gebaut.'},
      'correct': false,
    },
    {
      'id': 'match1',
      'type': 'matching',
      'prompt': {'de': 'Was gehört zusammen?'},
      'pairs': [
        {
          'left': {'de': '☀️'},
          'right': {'de': 'die Sonne'},
        },
        {
          'left': {'de': '🌙'},
          'right': {'de': 'der Mond'},
        },
      ],
    },
  ],
  'shorts': [
    {
      'id': 'video1',
      'title': {'de': 'Die Schöpfung in 60 Sekunden'},
      'url': 'https://media.example.org/schoepfung.mp4',
      'durationSeconds': 60,
    },
  ],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SchoolGrade', () {
    test('VS 1–4 and NMS 1–4 map to Schulstufe 1–8 and the two stages', () {
      expect(SchoolGrade.values.map((g) => g.schulstufe), [1, 2, 3, 4, 5, 6, 7, 8]);
      expect(SchoolGrade.vs3.code, 'VS 3');
      expect(SchoolGrade.nms1.code, 'NMS 1');
      expect(SchoolGrade.nms1.schulstufe, 5);
      expect(SchoolGrade.vs4.stage, AgeLevel.primary);
      expect(SchoolGrade.nms1.stage, AgeLevel.secondary);
      expect(SchoolGrade.nms2.label.de, 'NMS 2 · 6. Schulstufe');
      expect(SchoolGrade.nms2.label.tr, 'Ortaokul 2. sınıf (NMS 2)');
      expect(SchoolGrade.bySchulstufe(7), SchoolGrade.nms3);
    });
  });

  group('Profile with grade', () {
    test('the grade decides the stage', () {
      final p = Profile(name: 'Elif', avatar: '🐨', grade: SchoolGrade.nms1);
      expect(p.level, AgeLevel.secondary);
      final again = Profile.fromJson(p.toJson())!;
      expect(again.grade, SchoolGrade.nms1);
      expect(again.level, AgeLevel.secondary);
    });

    test('old profiles without grade still load; switching stage clears a mismatching grade', () {
      final old = Profile.fromJson({'name': 'Elif', 'avatar': '🦊', 'level': 'primary'})!;
      expect(old.grade, isNull);
      final withGrade = old.copyWith(grade: SchoolGrade.vs2);
      expect(withGrade.copyWith(name: 'Ela').grade, SchoolGrade.vs2);
      final secondary = withGrade.copyWith(level: AgeLevel.secondary);
      expect(secondary.grade, isNull);
      expect(secondary.level, AgeLevel.secondary);
    });
  });

  group('LangText', () {
    test('German is required and used as fallback', () {
      final t = LangText.fromJson({'de': 'Hallo', 'tr': 'Merhaba', 'xx': 'ignored'}, field: 't');
      expect(t.resolve('tr'), 'Merhaba');
      expect(t.resolve('en'), 'Hallo');
      expect(t.has('xx'), isFalse);
      expect(LangText.fromJson('Nur Deutsch', field: 't').de, 'Nur Deutsch');
      expect(
        () => LangText.fromJson({'tr': 'Merhaba'}, field: 't'),
        throwsA(isA<ContentFormatException>()),
      );
    });
  });

  group('SchoolCalendar', () {
    final calendar = Course.fromJson(courseJson()).calendar;

    test('counts school weeks from the start and skips break weeks', () {
      expect(calendar.schoolWeekOn(DateTime(2026, 9, 1)), 0, reason: 'before school starts');
      expect(calendar.schoolWeekOn(DateTime(2026, 9, 7)), 1);
      expect(calendar.schoolWeekOn(DateTime(2026, 9, 13)), 1, reason: 'Sunday of week 1');
      expect(calendar.schoolWeekOn(DateTime(2026, 9, 14)), 2);
      // Week of 26 Oct is entirely Herbstferien: not counted.
      expect(calendar.schoolWeekOn(DateTime(2026, 10, 19)), 7);
      expect(calendar.schoolWeekOn(DateTime(2026, 10, 28)), 7, reason: 'during the break');
      expect(calendar.schoolWeekOn(DateTime(2026, 11, 3)), 8);
      expect(calendar.breakOn(DateTime(2026, 10, 28))?.label.de, 'Herbstferien');
      expect(calendar.schoolWeekOn(DateTime(2027, 8, 1)), isNull, reason: 'summer holidays');
    });

    test('mondayOfWeek is the inverse', () {
      for (var week = 1; week <= 30; week++) {
        final monday = calendar.mondayOfWeek(week)!;
        expect(monday.weekday, DateTime.monday);
        expect(calendar.schoolWeekOn(monday), week);
      }
    });
  });

  group('Course', () {
    test('parses and round-trips', () {
      final c = Course.fromJson(courseJson());
      expect(c.grade, SchoolGrade.vs2);
      expect(c.subject, 'religion');
      expect(c.denomination, 'islam');
      expect(c.curriculum.country, 'AT');
      expect(c.subjectTitle?.resolve('tr'), 'Din Dersi');
      final again = Course.fromJson(jsonDecode(jsonEncode(c.toJson())));
      expect(again.calendar.breaks, hasLength(2));
      expect(again.title, c.title);
    });

    test('rejects unknown grades, bad school years and countries', () {
      for (final bad in [
        {...courseJson(), 'grade': 'gym1'},
        {...courseJson(), 'schoolYear': '2026'},
        {
          ...courseJson(),
          'curriculum': {
            'country': 'Austria',
            'title': {'de': 'x'},
          },
        },
        {
          ...courseJson(),
          'calendar': {'startDate': '07.09.2026', 'endDate': '2027-07-02'},
        },
      ]) {
        expect(() => Course.fromJson(bad), throwsA(isA<ContentFormatException>()));
      }
    });
  });

  group('WeekTopic', () {
    test('parses every material and exercise type plus shorts', () {
      final w = WeekTopic.fromJson(weekJson());
      expect(w.week, 1);
      expect(w.lehrplanArea?.de, 'Glaube und Gottesbild');
      expect(w.materials.map((m) => m.runtimeType), [
        ReadingText,
        Concept,
        StoryLink,
        MemoryLink,
      ], reason: 'unknown types are skipped, not fatal');
      expect(w.exercises.map((e) => e.runtimeType), [
        MultipleChoiceExercise,
        TrueFalseExercise,
        MatchingExercise,
      ]);
      final mc = w.exercises.first as MultipleChoiceExercise;
      expect(mc.options[mc.correct].de, 'Allah');
      expect((w.exercises[1] as TrueFalseExercise).correct, isFalse);
      expect(w.shorts.single.durationSeconds, 60);
      final again = WeekTopic.fromJson(jsonDecode(jsonEncode(w.toJson())));
      expect(again.toJson(), w.toJson());
    });

    test('a week without shorts or exercises is valid', () {
      final w = WeekTopic.fromJson({...weekJson(), 'shorts': null, 'exercises': null});
      expect(w.shorts, isEmpty);
      expect(w.exercises, isEmpty);
    });

    test('rejects broken content', () {
      Map<String, Object?> withExercise(Map<String, Object?> e) => {
        ...weekJson(),
        'exercises': [e],
      };
      final bad = <Map<String, Object?>>[
        {...weekJson(), 'week': 0},
        {...weekJson(), 'week': 99},
        withExercise({
          'id': 'x',
          'type': 'multipleChoice',
          'prompt': {'de': '?'},
          'options': [
            {'de': 'a'},
            {'de': 'b'},
          ],
          'correct': 5,
        }),
        withExercise({
          'id': 'x',
          'type': 'trueFalse',
          'statement': {'de': '?'},
          'correct': 'ja',
        }),
        withExercise({
          'id': 'x',
          'type': 'matching',
          'prompt': {'de': '?'},
          'pairs': [
            {
              'left': {'de': 'a'},
              'right': {'de': 'b'},
            },
          ],
        }),
        {
          ...weekJson(),
          'shorts': [
            {
              'id': 'v',
              'title': {'de': 'x'},
              'url': 'http://media.example.org/a.mp4',
            },
          ],
        },
        {
          ...weekJson(),
          'shorts': [
            {
              'id': 'v',
              'title': {'de': 'x'},
              'url': 'https://www.youtube.com/watch?v=abc',
            },
          ],
        },
        {
          ...weekJson(),
          'materials': [
            {'id': 'a', 'type': 'story', 'storyId': 'x'},
            {'id': 'a', 'type': 'memory', 'packId': 'y'},
          ],
        },
      ];
      for (final json in bad) {
        expect(() => WeekTopic.fromJson(json), throwsA(isA<ContentFormatException>()));
      }
    });
  });

  group('database & repositories', () {
    test('upgrades a version 2 database to version 3 and keeps progress', () async {
      sqfliteFfiInit();
      final dir = await Directory.systemTemp.createTemp('lernzeit_v3_');
      addTearDown(() => dir.delete(recursive: true));
      final path = '${dir.path}/old.db';
      final v2 = await AppDatabase.open(databaseFactoryFfiNoIsolate, path, version: 2);
      await v2.db.insert('earned_badges', {'badge_id': 'first-story', 'earned_at': 1});
      await v2.close();

      final v3 = await AppDatabase.open(databaseFactoryFfiNoIsolate, path);
      addTearDown(v3.close);
      final tables = await v3.db.rawQuery("SELECT name FROM sqlite_master WHERE type='table'");
      expect(tables.map((t) => t['name']), containsAll(['courses', 'week_topics']));
      expect(await v3.db.query('earned_badges'), hasLength(1));
    });

    test('courses by grade, weeks in order, search by topic', () async {
      final (db, _) = await openTestDatabase();
      final courses = CourseRepository(db);
      final weeks = WeekTopicRepository(db);

      await courses.upsertRemote(db.db, Course.fromJson(courseJson(id: 'test-vs2')));
      await courses.upsertRemote(
        db.db,
        Course.fromJson({...courseJson(id: 'test-nms1'), 'grade': 'nms1'}),
      );
      for (final (week, title) in [(3, 'Die Propheten'), (1, 'Die Schöpfung'), (2, 'Das Gebet')]) {
        await weeks.upsertRemote(
          db.db,
          WeekTopic.fromJson({
            ...weekJson(id: 'test-vs2-w0$week', week: week, courseId: 'test-vs2'),
            'title': {'de': title},
          }),
        );
      }

      final vs2 = await courses.courses(grade: SchoolGrade.vs2, subject: 'religion');
      expect(vs2.map((c) => c.id), contains('test-vs2'));
      expect(vs2.map((c) => c.id), contains('religion-islam-vs2-2026-27'), reason: 'bundled');
      expect(await courses.courses(grade: SchoolGrade.vs4, subject: 'mathematik'), isEmpty);
      expect(
        (await courses.courses(grade: SchoolGrade.nms1)).map((c) => c.id),
        contains('test-nms1'),
      );

      final list = await weeks.weeksOf('test-vs2');
      expect(list.map((w) => w.week), [1, 2, 3]);
      expect((await weeks.weekOf('test-vs2', 2))?.title.de, 'Das Gebet');
      expect((await weeks.search('test-vs2', 'gebet')).single.week, 2);
      expect((await weeks.search('test-vs2', 'Schöpfer')).map((w) => w.week), [
        1,
        2,
        3,
      ], reason: 'every sample week has the concept "der Schöpfer"');

      await weeks.markRemoved(db.db, 'test-vs2-w02');
      expect((await weeks.weeksOf('test-vs2')).map((w) => w.week), [1, 3]);
    });
  });
}
