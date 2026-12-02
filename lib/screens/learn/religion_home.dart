import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../core/app_scope.dart';
import '../../data/progress_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/curriculum.dart';
import '../../models/school_grade.dart';
import '../../models/subject.dart';
import '../../models/week_plan.dart';
import '../../services/content_sync.dart';
import '../../widgets/grade_picker.dart';
import '../../widgets/playful.dart';
import '../curriculum/course_screen.dart';
import '../home_screen.dart' show HomeMusic;
import '../profile_style_screen.dart';
import 'subject_choice_screen.dart';
import 'week_plan_screen.dart';

/// The calm start page for Religion: one card – "this week" – with the four
/// steps of the Wochenplan. Everything else is one tap away, not on screen.
class ReligionHome extends StatefulWidget {
  const ReligionHome({super.key});

  @override
  State<ReligionHome> createState() => _ReligionHomeState();
}

class _HomeData {
  const _HomeData(this.course, this.week, this.done);
  final Course? course;
  final WeekTopic? week;
  final Set<WeekPhase> done;
}

class _ReligionHomeState extends State<ReligionHome> {
  Future<_HomeData>? _data;
  SchoolGrade? _loadedFor;
  ContentSyncService? _sync;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync ??= AppScope.servicesOf(context).contentSync..addListener(_onSync);
    final grade = AppScope.of(context).profile?.grade;
    if (grade != _loadedFor) {
      _loadedFor = grade;
      _data = grade == null ? null : _load(grade);
    }
  }

  void _onSync() {
    final grade = _loadedFor;
    if (!mounted || grade == null || (_sync?.isRunning ?? true)) return;
    if (_sync?.lastResult?.changed ?? false) {
      setState(() {
        _data = _load(grade);
      });
    }
  }

  @override
  void dispose() {
    _sync?.removeListener(_onSync);
    super.dispose();
  }

  Future<_HomeData> _load(SchoolGrade grade) async {
    final services = AppScope.servicesOf(context);
    final today = AppScope.read(context).today;
    final courses = await services.courses.courses(grade: grade, subject: 'religion');
    if (courses.isEmpty) return const _HomeData(null, null, {});
    final course = courses.first;
    final weeks = await services.weeks.weeksOf(course.id);
    if (weeks.isEmpty) return _HomeData(course, null, const {});
    // This school week, or the last one before it (holidays), or the first.
    final now = course.calendar.schoolWeekOn(today) ?? weeks.last.week;
    final week = weeks.lastWhere((w) => w.week <= now, orElse: () => weeks.first);
    final progress = await services.progress.all(ProgressType.weekPhase);
    final done = {
      for (final p in WeekPhase.values)
        if (progress[p.progressId(week)]?.completed ?? false) p,
    };
    return _HomeData(course, week, done);
  }

  Future<void> _openPlan(Course course, WeekTopic week) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WeekPlanScreen(course: course, week: week),
      ),
    );
    if (mounted && _loadedFor != null) {
      setState(() {
        _data = _load(_loadedFor!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final profile = state.profile!;
    final text = Theme.of(context).textTheme;

    return HomeMusic(
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 24),
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        key: const Key('profileButton'),
                        onTap: () => Navigator.of(
                          context,
                        ).push(MaterialPageRoute<void>(builder: (_) => const ProfileStyleScreen())),
                        child: Text(profile.avatar, style: const TextStyle(fontSize: 40)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l.helloName(profile.name),
                          style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        key: const Key('changeSubjectButton'),
                        tooltip: l.changeSubject,
                        icon: Text(Subject.religion.emoji, style: const TextStyle(fontSize: 26)),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const SubjectChoiceScreen(canClose: true),
                          ),
                        ),
                      ),
                      IconButton(
                        key: const Key('parentButton'),
                        tooltip: l.parentArea,
                        icon: const Icon(Icons.lock_outline_rounded),
                        onPressed: () => openParentArea(state),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (profile.grade == null) ...[
                    Text(l.chooseGradeTitle, style: text.titleLarge),
                    const SizedBox(height: 12),
                    const GradePicker(),
                  ] else
                    FutureBuilder<_HomeData>(
                      future: _data,
                      builder: (context, snapshot) {
                        final data = snapshot.data;
                        if (data == null) {
                          return const Padding(
                            padding: EdgeInsets.all(48),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final course = data.course;
                        final week = data.week;
                        if (course == null || week == null) {
                          return Padding(
                            padding: const EdgeInsets.all(32),
                            child: Text(
                              l.noTopicYet,
                              textAlign: TextAlign.center,
                              style: text.titleMedium,
                            ),
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            PopIn(
                              child: _ThisWeekHero(
                                week: week,
                                done: data.done,
                                language: state.curriculumLanguage,
                                onOpen: () => _openPlan(course, week),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextButton.icon(
                              key: const Key('allWeeksButton'),
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => CourseScreen(course: course),
                                ),
                              ),
                              icon: const Icon(Icons.calendar_month_rounded),
                              label: Text(l.allWeeks),
                            ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThisWeekHero extends StatelessWidget {
  const _ThisWeekHero({
    required this.week,
    required this.done,
    required this.language,
    required this.onOpen,
  });

  final WeekTopic week;
  final Set<WeekPhase> done;
  final String language;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final color = Subject.religion.color;
    final allDone = done.length == WeekPhase.values.length;
    return Squishy(
      key: const Key('thisWeekHero'),
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color, Color.lerp(color, const Color(0xFF4F8EF7), 0.45)!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.35),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              '${l.thisWeek} · ${l.schoolWeek(week.week)}',
              style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Bobbing(child: Text(week.emoji, style: const TextStyle(fontSize: 76))),
            const SizedBox(height: 6),
            Text(
              week.title.resolve(language),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w900,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final (i, p) in WeekPhase.values.indexed) ...[
                  if (i > 0)
                    Container(
                      width: 18,
                      height: 3,
                      color: Colors.white.withValues(alpha: done.contains(p) ? 0.9 : 0.35),
                    ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done.contains(p) ? Colors.white : Colors.white.withValues(alpha: 0.22),
                    ),
                    child: Text(
                      done.contains(p) ? '✅' : p.emoji,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(40),
              ),
              child: Text(
                allDone ? '🏆 ${l.goalReached}' : (done.isEmpty ? l.startButton : l.continuePlan),
                style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
