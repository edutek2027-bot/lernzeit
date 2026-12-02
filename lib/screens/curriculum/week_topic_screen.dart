import 'package:material_ui/material_ui.dart';

import '../../core/app_scope.dart';
import '../../core/theme.dart';
import '../../data/progress_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/curriculum.dart';
import '../../models/memory_game.dart';
import '../../models/profile.dart';
import '../../models/story.dart';
import '../../models/week_plan.dart';
import '../../models/word_pack.dart';
import '../../widgets/star_row.dart';
import '../memory/memory_game_screen.dart';
import '../stories/story_player_screen.dart';
import 'exercise_screen.dart';
import 'short_player_screen.dart';
import 'worksheet_screen.dart';

/// One Schulwoche: the Wochenthema with its goals and Lernmaterial.
class WeekTopicScreen extends StatefulWidget {
  const WeekTopicScreen({super.key, required this.course, required this.week});

  final Course course;
  final WeekTopic week;

  /// Progress id of a material of a week.
  static String materialId(WeekTopic week, LearningMaterial m) => '${week.id}:${m.id}';

  /// A reading text as a story, so the story player can read it aloud with
  /// highlighting (one paragraph at a time).
  static Story readingAsStory(WeekTopic week, ReadingText text, String language) {
    final lang = text.paragraphs.every((p) => p.has(language)) ? language : 'de';
    return Story(
      id: 'material-${week.id}-${text.id}',
      version: 1,
      language: lang,
      levels: AgeLevel.values,
      minAge: 6,
      maxAge: 14,
      title: text.title.resolve(lang),
      coverEmoji: week.emoji,
      coverColor: const Color(0xFF5B5BD6),
      segments: [
        for (var i = 0; i < text.paragraphs.length; i++)
          StorySegment(text: text.paragraphs[i].resolve(lang), newParagraph: i > 0),
      ],
    );
  }

  @override
  State<WeekTopicScreen> createState() => _WeekTopicScreenState();
}

class _WeekTopicScreenState extends State<WeekTopicScreen> {
  Future<_Links>? _links;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _links ??= _load();
  }

  Future<_Links> _load() async {
    final services = AppScope.servicesOf(context);
    final stories = {for (final s in await services.stories.stories(allCategories: true)) s.id: s};
    final packs = {for (final p in await services.wordPacks.packs()) p.id: p};
    final progress = await services.progress.all(ProgressType.material);
    final exercises = await services.progress.get(ProgressType.weekExercises, widget.week.id);
    return _Links(stories, packs, progress, exercises);
  }

  void _reload() {
    if (!mounted) return;
    setState(() {
      _links = _load();
    });
  }

  Future<void> _markDone(LearningMaterial m) async {
    await AppScope.servicesOf(context).progress.recordCompletion(
      ProgressType.material,
      WeekTopicScreen.materialId(widget.week, m),
      stars: 0,
    );
    _reload();
  }

  Future<void> _push(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
    _reload();
  }

  /// Memory board size by grade: small boards for the youngest.
  MemoryGrid _gridForGrade() {
    final grade = AppScope.read(context).profile?.grade;
    if (grade == null || grade.schulstufe <= 2) return MemoryGrid.small;
    if (grade.schulstufe <= 4) return MemoryGrid.medium;
    return MemoryGrid.large;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final lang = state.curriculumLanguage;
    final material = MaterialLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final week = widget.week;
    final monday = widget.course.calendar.mondayOfWeek(week.week);
    final learning = [
      for (final m in week.materials)
        if (m is! TeacherInfo && m is! ResearchLink && m is! Worksheet) m,
    ];
    final worksheets = WorksheetBuilder.of(week);
    final research = week.materials.whereType<ResearchLink>().toList();
    final questions = [
      for (final e in week.quiz)
        switch (e) {
          MultipleChoiceExercise(:final prompt) => prompt.resolve(lang),
          TrueFalseExercise(:final statement) => statement.resolve(lang),
          MatchingExercise(:final prompt) => prompt.resolve(lang),
        },
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l.schoolWeek(week.week)),
        actions: [
          Builder(
            builder: (context) => IconButton(
              key: const Key('shareWeek'),
              tooltip: l.shareWeek,
              icon: const Icon(Icons.share_rounded),
              onPressed: () => shareOrCopy(
                context,
                WeekSummary.text(week, lang, (
                  goals: l.goalsTitle,
                  info: l.kindInfo,
                  concepts: l.conceptsTitle,
                  worksheet: l.kindWorksheet,
                  questions: l.questionsTitle,
                  links: l.researchTitle,
                )),
                subject: week.title.resolve(lang),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: FutureBuilder<_Links>(
              future: _links,
              builder: (context, snapshot) {
                final links = snapshot.data;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(week.emoji, style: const TextStyle(fontSize: 52)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                week.title.resolve(lang),
                                key: const Key('weekTitle'),
                                style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              if (monday != null)
                                Text(
                                  l.weekRange(
                                    material.formatShortMonthDay(monday),
                                    material.formatShortMonthDay(
                                      monday.add(const Duration(days: 4)),
                                    ),
                                  ),
                                  style: text.bodyMedium,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (week.lehrplanArea != null) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Chip(
                          avatar: const Icon(Icons.school_rounded, size: 18),
                          label: Text(week.lehrplanArea!.resolve(lang)),
                        ),
                      ),
                    ],
                    if (week.summary != null) ...[
                      const SizedBox(height: 8),
                      Text(week.summary!.resolve(lang), style: text.titleMedium),
                    ],
                    if (week.goals.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _SectionTitle(icon: '🎯', title: l.goalsTitle),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            children: [
                              for (final g in week.goals)
                                ListTile(
                                  dense: true,
                                  leading: Icon(Icons.check_rounded, color: scheme.primary),
                                  title: Text(g.resolve(lang), style: text.bodyLarge),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    // Information from the teacher comes first, readable
                    // right away without a tap.
                    for (final info in week.materials.whereType<TeacherInfo>())
                      _TeacherInfoCard(key: Key('material_${info.id}'), info: info, lang: lang),
                    if (learning.isNotEmpty || worksheets.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _SectionTitle(icon: '📚', title: l.materialsTitle),
                      if (links == null)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else ...[
                        for (final m in learning) _material(context, m, links, lang),
                        for (final w in worksheets) _material(context, w, links, lang),
                      ],
                    ],
                    if (research.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _SectionTitle(icon: '🔎', title: l.researchTitle),
                      if (links != null)
                        for (final m in research) _material(context, m, links, lang),
                    ],
                    if (week.exercises.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _SectionTitle(icon: '✏️', title: l.exercisesTitle),
                      Card(
                        color: scheme.tertiaryContainer,
                        child: ListTile(
                          key: const Key('startExercises'),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: const Text('✏️', style: TextStyle(fontSize: 34)),
                          title: Text(
                            l.exercisesStart,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: scheme.onTertiaryContainer,
                            ),
                          ),
                          subtitle: Text(
                            l.exercisesCount(week.exercises.length),
                            style: TextStyle(color: scheme.onTertiaryContainer),
                          ),
                          trailing: StarRow(filled: links?.exercises?.stars ?? 0, size: 20),
                          onTap: () => _push(ExerciseScreen(week: week)),
                        ),
                      ),
                    ],
                    if (questions.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Card(
                        child: ExpansionTile(
                          key: const Key('weekQuestions'),
                          shape: const Border(),
                          leading: const Text('❓', style: TextStyle(fontSize: 28)),
                          title: Text(
                            l.questionsTitle,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          subtitle: Text(l.questionsHint),
                          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          expandedCrossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < questions.length; i++)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Text('${i + 1}. ${questions[i]}', style: text.bodyLarge),
                              ),
                          ],
                        ),
                      ),
                    ],
                    // Shorts are optional; without them (or offline) the week
                    // works exactly the same.
                    if (week.shorts.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _SectionTitle(icon: '🎬', title: l.shortsTitle),
                      for (final short in week.shorts)
                        _MaterialTile(
                          key: Key('short_${short.id}'),
                          icon: short.posterEmoji,
                          kind: short.durationSeconds == null
                              ? l.shortsTitle
                              : '${l.shortsTitle} · ${l.shortSeconds(short.durationSeconds!)}',
                          title: short.title.resolve(lang),
                          done: false,
                          onTap: () => _push(ShortPlayerScreen(short: short)),
                        ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _material(BuildContext context, LearningMaterial m, _Links links, String lang) {
    final l = AppLocalizations.of(context);
    final done = links.progress[WeekTopicScreen.materialId(widget.week, m)]?.completed ?? false;
    switch (m) {
      case ReadingText():
        return _MaterialTile(
          key: Key('material_${m.id}'),
          icon: '📄',
          kind: l.kindReadingText,
          title: m.title.resolve(lang),
          done: done,
          onTap: () => _push(
            StoryPlayerScreen(
              story: WeekTopicScreen.readingAsStory(widget.week, m, lang),
              autoplay: false,
              progressType: ProgressType.material,
              progressId: WeekTopicScreen.materialId(widget.week, m),
            ),
          ),
        );
      case Concept():
        return _ConceptCard(
          key: Key('material_${m.id}'),
          concept: m,
          language: lang,
          done: done,
          onRevealed: () => _markDone(m),
        );
      case StoryLink():
        final story = links.stories[m.storyId];
        return _MaterialTile(
          key: Key('material_${m.id}'),
          icon: story?.coverEmoji ?? '🎧',
          kind: l.kindStory,
          title: story?.title ?? l.contentNotAvailable,
          done: done,
          onTap: story == null
              ? null
              : () {
                  _markDone(m);
                  _push(StoryPlayerScreen(story: story));
                },
        );
      case MemoryLink():
        final pack = links.packs[m.packId];
        return _MaterialTile(
          key: Key('material_${m.id}'),
          icon: pack?.iconEmoji ?? '🃏',
          kind: l.kindMemory,
          title:
              pack?.title.resolve(Localizations.localeOf(context).languageCode) ??
              l.contentNotAvailable,
          done: done,
          onTap: pack == null
              ? null
              : () {
                  _markDone(m);
                  _push(MemoryGameScreen(pack: pack, grid: _gridForGrade()));
                },
        );
      case Worksheet():
        return _MaterialTile(
          key: Key('material_${m.id}'),
          icon: '📝',
          kind: '${l.kindWorksheet} · ${l.worksheetTasks(m.tasks.length)}',
          title: m.title.resolve(lang),
          done: done,
          onTap: () async {
            final finished = await Navigator.of(context).push<bool>(
              MaterialPageRoute(
                builder: (_) => WorksheetScreen(week: widget.week, worksheet: m),
              ),
            );
            if (finished == true) {
              await _markDone(m);
            } else {
              _reload();
            }
          },
        );
      case ResearchLink():
        return _MaterialTile(
          key: Key('material_${m.id}'),
          icon: m.emoji ?? '🔗',
          kind: [
            '${l.kindLink} · ${Uri.parse(m.url).host}',
            if (m.task != null) m.task!.resolve(lang),
          ].join('\n'),
          title: m.title.resolve(lang),
          done: done,
          onTap: () async {
            if (await openResearchLink(context, m.url)) await _markDone(m);
          },
        );
      case TeacherInfo():
        return _TeacherInfoCard(key: Key('material_${m.id}'), info: m, lang: lang);
    }
  }
}

class _Links {
  _Links(this.stories, this.packs, this.progress, this.exercises);

  final Map<String, Story> stories;
  final Map<String, WordPack> packs;
  final Map<String, ProgressEntry> progress;

  /// Best result of this week's Übungen, if played.
  final ProgressEntry? exercises;
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

  final String icon;
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 4),
    child: Text(
      '$icon  $title',
      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
    ),
  );
}

class _MaterialTile extends StatelessWidget {
  const _MaterialTile({
    super.key,
    required this.icon,
    required this.kind,
    required this.title,
    required this.done,
    required this.onTap,
  });

  final String icon;
  final String kind;
  final String title;
  final bool done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Text(icon, style: const TextStyle(fontSize: 34)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(kind),
        trailing: done
            ? Icon(Icons.check_circle_rounded, color: LernzeitTheme.success)
            : Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
        enabled: onTap != null,
        onTap: onTap,
      ),
    );
  }
}

/// A key term; tapping reveals (and reads aloud) the explanation.
class _ConceptCard extends StatefulWidget {
  const _ConceptCard({
    super.key,
    required this.concept,
    required this.language,
    required this.done,
    required this.onRevealed,
  });

  final Concept concept;
  final String language;
  final bool done;
  final VoidCallback onRevealed;

  @override
  State<_ConceptCard> createState() => _ConceptCardState();
}

class _ConceptCardState extends State<_ConceptCard> {
  bool _open = false;

  static const _tts = {'de': 'de-DE', 'tr': 'tr-TR', 'en': 'en-US'};

  void _toggle() {
    setState(() => _open = !_open);
    if (!_open) return;
    final state = AppScope.read(context);
    final c = widget.concept;
    final lang = widget.language;
    final spoken = c.explanation.has(lang) ? lang : 'de';
    if (state.soundEnabled) {
      AppScope.speechOf(context).speak(
        '${c.term.resolve(spoken)}. ${c.explanation.resolve(spoken)}',
        language: _tts[spoken]!,
      );
    }
    if (!widget.done) widget.onRevealed();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final c = widget.concept;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: _open ? scheme.secondaryContainer : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: _toggle,
        child: AnimatedSize(
          duration: const Duration(milliseconds: 250),
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(c.emoji ?? '💡', style: const TextStyle(fontSize: 32)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.term.resolve(widget.language),
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                          ),
                          Text(
                            _open ? l.kindConcept : '${l.kindConcept} · ${l.conceptTapToReveal}',
                          ),
                        ],
                      ),
                    ),
                    if (widget.done)
                      const Icon(Icons.check_circle_rounded, color: LernzeitTheme.success),
                  ],
                ),
                if (_open) ...[
                  const SizedBox(height: 10),
                  Text(
                    c.explanation.resolve(widget.language),
                    key: Key('conceptExplanation_${c.id}'),
                    style: Theme.of(context).textTheme.bodyLarge,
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

/// Information from the teacher, always open.
class _TeacherInfoCard extends StatelessWidget {
  const _TeacherInfoCard({super.key, required this.info, required this.lang});

  final TeacherInfo info;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(top: 16),
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(info.emoji ?? '👩‍🏫', style: const TextStyle(fontSize: 30)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    info.title?.resolve(lang) ?? l.kindInfo,
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    info.body.resolve(lang),
                    style: text.bodyLarge?.copyWith(color: scheme.onPrimaryContainer),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
