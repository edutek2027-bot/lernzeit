import 'package:material_ui/material_ui.dart';

import '../../core/app_scope.dart';
import '../../data/progress_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/curriculum.dart';
import '../../services/content_sync.dart';
import '../../widgets/curriculum_language_chips.dart';
import 'week_topic_screen.dart';

/// A course over the school year: "This week" (from the school calendar,
/// holidays included), all weekly topics by week or grouped by curriculum
/// area, and a topic search.
class CourseScreen extends StatefulWidget {
  const CourseScreen({super.key, required this.course});

  final Course course;

  @override
  State<CourseScreen> createState() => _CourseScreenState();
}

enum _View { byWeek, byTopic }

class _CourseScreenState extends State<CourseScreen> {
  Future<(List<WeekTopic>, Map<String, ProgressEntry>)>? _data;
  _View _view = _View.byWeek;
  String _query = '';
  final _search = TextEditingController();

  ContentSyncService? _sync;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load();
    _sync ??= AppScope.servicesOf(context).contentSync..addListener(_onSync);
  }

  /// New weekly topics arrived while the course is open: show them.
  void _onSync() {
    final result = _sync?.lastResult;
    if (mounted && !(_sync?.isRunning ?? true) && (result?.changed ?? false)) {
      setState(() {
        _data = _load();
      });
    }
  }

  Future<(List<WeekTopic>, Map<String, ProgressEntry>)> _load() async {
    final services = AppScope.servicesOf(context);
    return (
      await services.weeks.weeksOf(widget.course.id),
      await services.progress.all(ProgressType.material),
    );
  }

  @override
  void dispose() {
    _sync?.removeListener(_onSync);
    _search.dispose();
    super.dispose();
  }

  Future<void> _open(WeekTopic week) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WeekTopicScreen(course: widget.course, week: week),
      ),
    );
    if (mounted) {
      setState(() {
        _data = _load();
      });
    }
  }

  /// Same matching as WeekTopicRepository.search, on the loaded list.
  bool _matches(WeekTopic w, String lang) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    bool hit(String? s) => s != null && s.toLowerCase().contains(q);
    return hit(w.title.resolve(lang)) ||
        hit(w.title.de) ||
        hit(w.summary?.resolve(lang)) ||
        hit(w.lehrplanArea?.resolve(lang)) ||
        w.materials.whereType<Concept>().any((c) => hit(c.term.resolve(lang)) || hit(c.term.de));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final lang = state.curriculumLanguage;
    final ui = Localizations.localeOf(context).languageCode;
    final course = widget.course;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text('${course.emoji}  ${course.title.resolve(ui)}')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: FutureBuilder(
              future: _data,
              builder: (context, snapshot) {
                final data = snapshot.data;
                if (data == null) return const Center(child: CircularProgressIndicator());
                final (weeks, progress) = data;
                int done(WeekTopic w) => w.materials
                    .where((m) => progress['${w.id}:${m.id}']?.completed ?? false)
                    .length;
                final visible = weeks.where((w) => _matches(w, lang)).toList();

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    Text(
                      l.curriculumSource(course.curriculum.title.resolve(ui)),
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    const CurriculumLanguageChips(),
                    const SizedBox(height: 12),
                    _ThisWeekCard(course: course, weeks: weeks, onOpen: _open),
                    const SizedBox(height: 16),
                    TextField(
                      key: const Key('topicSearch'),
                      controller: _search,
                      decoration: InputDecoration(
                        hintText: l.searchTopic,
                        prefixIcon: const Icon(Icons.search_rounded),
                        isDense: true,
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<_View>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(value: _View.byWeek, label: Text(l.byWeek)),
                        ButtonSegment(value: _View.byTopic, label: Text(l.byTopic)),
                      ],
                      selected: {_view},
                      onSelectionChanged: (v) => setState(() => _view = v.first),
                    ),
                    const SizedBox(height: 12),
                    if (visible.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(l.noTopicFound, textAlign: TextAlign.center),
                      )
                    else if (_view == _View.byWeek)
                      for (final w in visible)
                        _WeekTile(week: w, language: lang, done: done(w), onTap: () => _open(w))
                    else
                      ..._grouped(visible, lang, l).entries.expand(
                        (group) => [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
                            child: Text(
                              group.key,
                              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          for (final w in group.value)
                            _WeekTile(
                              week: w,
                              language: lang,
                              done: done(w),
                              onTap: () => _open(w),
                            ),
                        ],
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Weeks grouped by curriculum area, in the order the areas first appear.
  Map<String, List<WeekTopic>> _grouped(List<WeekTopic> weeks, String lang, AppLocalizations l) {
    final groups = <String, List<WeekTopic>>{};
    for (final w in weeks) {
      groups.putIfAbsent(w.lehrplanArea?.resolve(lang) ?? l.otherTopics, () => []).add(w);
    }
    return groups;
  }
}

/// Highlights the current Schulwoche: its topic, a holiday notice, or the
/// start/end of the school year.
class _ThisWeekCard extends StatelessWidget {
  const _ThisWeekCard({required this.course, required this.weeks, required this.onOpen});

  final Course course;
  final List<WeekTopic> weeks;
  final ValueChanged<WeekTopic> onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final lang = state.curriculumLanguage;
    final ui = Localizations.localeOf(context).languageCode;
    final material = MaterialLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final today = state.today;
    final calendar = course.calendar;
    final weekNo = calendar.schoolWeekOn(today);
    final holiday = calendar.breakOn(today);
    final topic = weekNo == null || weekNo == 0
        ? null
        : weeks.where((w) => w.week == weekNo).firstOrNull;

    final String status;
    if (weekNo == null) {
      status = l.schoolYearOver;
    } else if (weekNo == 0) {
      status = l.schoolYearNotStarted(material.formatMediumDate(calendar.startDate));
    } else if (holiday != null) {
      status = l.holidayNow(holiday.label.resolve(ui));
    } else if (topic == null) {
      status = l.noTopicThisWeek;
    } else {
      status = '';
    }

    return Card(
      key: const Key('thisWeekCard'),
      color: scheme.primaryContainer,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: topic == null ? null : () => onOpen(topic),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                weekNo != null && weekNo > 0
                    ? '${l.thisWeek} · ${l.schoolWeek(weekNo)}'
                    : l.thisWeek,
                style: TextStyle(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (topic != null)
                Row(
                  children: [
                    Text(topic.emoji, style: const TextStyle(fontSize: 44)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            topic.title.resolve(lang),
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                          if (topic.summary != null)
                            Text(
                              topic.summary!.resolve(lang),
                              style: TextStyle(color: scheme.onPrimaryContainer),
                            ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: scheme.onPrimaryContainer),
                  ],
                ),
              if (status.isNotEmpty)
                Text(
                  status,
                  key: const Key('thisWeekStatus'),
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: scheme.onPrimaryContainer),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekTile extends StatelessWidget {
  const _WeekTile({
    required this.week,
    required this.language,
    required this.done,
    required this.onTap,
  });

  final WeekTopic week;
  final String language;
  final int done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final total = week.materials.length;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        key: Key('week_${week.week}'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: scheme.secondaryContainer,
          child: Text(
            '${week.week}',
            style: TextStyle(fontWeight: FontWeight.w800, color: scheme.onSecondaryContainer),
          ),
        ),
        title: Text(
          '${week.emoji}  ${week.title.resolve(language)}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          [
            l.schoolWeek(week.week),
            if (week.lehrplanArea != null) week.lehrplanArea!.resolve(language),
          ].join(' · '),
        ),
        trailing: total == 0
            ? null
            : (done >= total
                  ? Icon(Icons.check_circle_rounded, color: scheme.primary)
                  : Text(l.materialsDone(done, total))),
        onTap: onTap,
      ),
    );
  }
}
