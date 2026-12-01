import 'package:material_ui/material_ui.dart';

import '../../core/app_scope.dart';
import '../../l10n/app_localizations.dart';
import '../../models/curriculum.dart';
import '../../models/school_grade.dart';
import '../../services/content_sync.dart';
import '../../widgets/grade_picker.dart';
import 'course_screen.dart';

/// "School": the courses of the child's grade (Religion first; other
/// subjects appear as soon as the founder publishes them). Asks for the
/// grade first if it is not set yet.
class CourseListScreen extends StatefulWidget {
  const CourseListScreen({super.key, this.subject});

  /// Show only one subject (e.g. "religion"), or all subjects when null.
  final String? subject;

  @override
  State<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> {
  bool _changingGrade = false;
  Future<List<Course>>? _courses;
  SchoolGrade? _loadedFor;

  ContentSyncService? _sync;

  /// New courses arrived while the list is open: reload.
  void _onSync() {
    final result = _sync?.lastResult;
    final grade = mounted ? AppScope.read(context).profile?.grade : null;
    if (grade != null && !(_sync?.isRunning ?? true) && (result?.changed ?? false)) {
      setState(() {
        _courses = AppScope.servicesOf(context).courses
            .courses(grade: grade, subject: widget.subject);
      });
    }
  }

  @override
  void dispose() {
    _sync?.removeListener(_onSync);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync ??= AppScope.servicesOf(context).contentSync..addListener(_onSync);
    final grade = AppScope.of(context).profile?.grade;
    if (grade != null && grade != _loadedFor) {
      _loadedFor = grade;
      _courses = AppScope.servicesOf(context).courses
          .courses(grade: grade, subject: widget.subject);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ui = Localizations.localeOf(context).languageCode;
    final grade = AppScope.of(context).profile?.grade;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text('🏫  ${l.schoolTitle}')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (grade == null || _changingGrade) ...[
                  Text(l.chooseGradeTitle, style: text.titleLarge),
                  const SizedBox(height: 12),
                  GradePicker(onChanged: (_) => setState(() => _changingGrade = false)),
                ] else ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          grade.label.resolve(ui),
                          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      TextButton.icon(
                        key: const Key('changeGrade'),
                        onPressed: () => setState(() => _changingGrade = true),
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        label: Text(l.gradeChange),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  FutureBuilder<List<Course>>(
                    future: _courses,
                    builder: (context, snapshot) {
                      final courses = snapshot.data;
                      if (courses == null) {
                        return const Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      if (courses.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text(
                            l.noCoursesForGrade,
                            textAlign: TextAlign.center,
                            style: text.titleMedium,
                          ),
                        );
                      }
                      return Column(
                        children: [
                          for (final c in courses)
                            Card(
                              child: ListTile(
                                key: Key('course_${c.id}'),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                leading: Text(c.emoji, style: const TextStyle(fontSize: 36)),
                                title: Text(
                                  c.title.resolve(ui),
                                  style: const TextStyle(fontWeight: FontWeight.w800),
                                ),
                                subtitle: Text(
                                  '${c.schoolYear} · ${l.curriculumSource(c.curriculum.title.resolve(ui))}',
                                ),
                                trailing: const Icon(Icons.chevron_right_rounded),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(builder: (_) => CourseScreen(course: c)),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
