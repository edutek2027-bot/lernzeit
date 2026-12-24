import 'package:material_ui/material_ui.dart';

import '../../core/app_scope.dart';
import '../../data/progress_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/curriculum.dart';
import '../../models/subject.dart';
import '../../models/week_plan.dart';
import '../../services/audio_service.dart';
import '../../services/speech_service.dart';
import '../../widgets/playful.dart';
import '../curriculum/exercise_screen.dart';
import '../curriculum/week_topic_screen.dart';
import 'quiz_game_screen.dart';
import '../../widgets/mascot.dart';

/// The Wochenplan of one topic: goals, then four steps – learn
/// (Erarbeitung), practise (Sicherung), quiz game, and the self-check
/// whether the Lernziel was reached.
class WeekPlanScreen extends StatefulWidget {
  const WeekPlanScreen({super.key, required this.course, required this.week});

  final Course course;
  final WeekTopic week;

  @override
  State<WeekPlanScreen> createState() => _WeekPlanScreenState();
}

class _WeekPlanScreenState extends State<WeekPlanScreen> {
  Future<Map<WeekPhase, ProgressEntry>>? _progress;

  WeekTopic get week => widget.week;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _progress ??= _load();
  }

  Future<Map<WeekPhase, ProgressEntry>> _load() async {
    final all = await AppScope.servicesOf(context).progress.all(ProgressType.weekPhase);
    return {
      for (final p in WeekPhase.values)
        if (all[p.progressId(week)] case final entry? when entry.completed) p: entry,
    };
  }

  Future<void> _record(WeekPhase phase, int stars) async {
    await AppScope.servicesOf(context).progress
        .recordCompletion(ProgressType.weekPhase, phase.progressId(week), stars: stars);
  }

  Future<void> _open(WeekPhase phase) async {
    final nav = Navigator.of(context);
    final services = AppScope.servicesOf(context);
    switch (phase) {
      case WeekPhase.learn:
        final done = await nav.push<bool>(
          MaterialPageRoute(
            builder: (_) => LearnPhaseScreen(course: widget.course, week: week),
          ),
        );
        if (done ?? false) await _record(phase, 3);
      case WeekPhase.practice:
        if (week.exercises.isEmpty) {
          await _record(phase, 3);
        } else {
          await nav.push<void>(MaterialPageRoute(builder: (_) => ExerciseScreen(week: week)));
          final entry = await services.progress.get(ProgressType.weekExercises, week.id);
          if (entry?.completed ?? false) await _record(phase, entry!.stars);
        }
      case WeekPhase.quiz:
        final game = await nav.push<QuizGame>(
          MaterialPageRoute(builder: (_) => QuizGameScreen(week: week)),
        );
        if (game != null && game.isFinished) await _record(phase, game.stars);
      case WeekPhase.check:
        final ratings = await nav.push<List<SelfRating>>(
          MaterialPageRoute(builder: (_) => SelfCheckScreen(week: week)),
        );
        if (ratings != null) await _record(phase, ratings.contains(SelfRating.no) ? 1 : 3);
    }
    if (mounted) {
      setState(() {
        _progress = _load();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = AppScope.of(context).curriculumLanguage;
    final text = Theme.of(context).textTheme;
    final color = Subject.religion.color;

    return Scaffold(
      appBar: AppBar(
        title: Text('${week.emoji}  ${week.title.resolve(lang)}', overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: FutureBuilder(
              future: _progress,
              builder: (context, snapshot) {
                final done = snapshot.data ?? const {};
                final next = WeekPhase.values.where((p) => !done.containsKey(p)).firstOrNull;
                final reached =
                    (done[WeekPhase.quiz]?.stars ?? 0) >= 2 &&
                    (done[WeekPhase.check]?.stars ?? 0) == 3;
                return Confetti(
                  key: ValueKey(reached),
                  active: reached,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      if (reached)
                        PopIn(
                          child: Container(
                            key: const Key('goalReachedBanner'),
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFC93C),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Row(
                              children: [
                                const Mascot(size: 72, mood: MascotMood.cheer),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '🏆  ${l.goalReached}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (week.goals.isNotEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.weekPlanGoals,
                                  style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 8),
                                for (final g in week.goals)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 3),
                                    child: Text('🎯  ${g.resolve(lang)}'),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),
                      for (final (i, p) in WeekPhase.values.indexed)
                        PopIn(
                          delay: Duration(milliseconds: 80 * i),
                          child: _PhaseTile(
                            phase: p,
                            entry: done[p],
                            isNext: p == next,
                            color: color,
                            onTap: () => _open(p),
                          ),
                        ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        key: const Key('moreAboutTopic'),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => WeekTopicScreen(course: widget.course, week: week),
                          ),
                        ),
                        icon: const Icon(Icons.menu_book_rounded),
                        label: Text(l.moreAboutTopic),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _PhaseTile extends StatelessWidget {
  const _PhaseTile({
    required this.phase,
    required this.entry,
    required this.isNext,
    required this.color,
    required this.onTap,
  });

  final WeekPhase phase;
  final ProgressEntry? entry;
  final bool isNext;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (title, hint) = switch (phase) {
      WeekPhase.learn => (l.phaseLearn, l.phaseLearnHint),
      WeekPhase.practice => (l.phasePractice, l.phasePracticeHint),
      WeekPhase.quiz => (l.phaseQuiz, l.phaseQuizHint),
      WeekPhase.check => (l.phaseCheck, l.phaseCheckHint),
    };
    final done = entry != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Squishy(
        key: Key('phase_${phase.name}'),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isNext ? color : Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color.withValues(alpha: isNext ? 1 : 0.3), width: 2),
          ),
          child: Row(
            children: [
              Text(done ? '✅' : phase.emoji, style: const TextStyle(fontSize: 34)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: isNext ? Colors.white : null,
                      ),
                    ),
                    Text(hint, style: TextStyle(color: isNext ? Colors.white70 : null)),
                  ],
                ),
              ),
              if (done && phase != WeekPhase.learn)
                Text('⭐' * entry!.stars, style: const TextStyle(fontSize: 16)),
              if (isNext) const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 34),
            ],
          ),
        ),
      ),
    );
  }
}

/// Erarbeitung: the week's texts and concepts, one calm card at a time,
/// each can be read aloud.
class LearnPhaseScreen extends StatefulWidget {
  const LearnPhaseScreen({super.key, required this.course, required this.week});

  final Course course;
  final WeekTopic week;

  @override
  State<LearnPhaseScreen> createState() => _LearnPhaseScreenState();
}

class _LearnCard {
  const _LearnCard({this.heading, required this.body, this.emoji, this.term});
  final String? heading;
  final String body;
  final String? emoji;
  final String? term;
  String get speech => [?term, body].join('. ');
}

class _LearnPhaseScreenState extends State<LearnPhaseScreen> {
  final _pages = PageController();
  int _page = 0;
  late SpeechService _speech;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _speech = AppScope.servicesOf(context).speech;
  }

  List<_LearnCard> _cards(String lang) {
    final week = widget.week;
    final cards = <_LearnCard>[];
    for (final m in week.materials) {
      switch (m) {
        case ReadingText(:final title, :final paragraphs):
          for (final p in paragraphs) {
            cards.add(_LearnCard(heading: title.resolve(lang), body: p.resolve(lang)));
          }
        case Concept(:final term, :final explanation, :final emoji):
          cards.add(
            _LearnCard(
              term: term.resolve(lang),
              body: explanation.resolve(lang),
              emoji: emoji ?? '💡',
            ),
          );
        case TeacherInfo(:final title, :final body, :final emoji):
          cards.add(
            _LearnCard(heading: title?.resolve(lang), body: body.resolve(lang), emoji: emoji),
          );
        default:
          break;
      }
    }
    if (cards.isEmpty) {
      cards.add(_LearnCard(body: (week.summary ?? week.title).resolve(lang), emoji: week.emoji));
    }
    return cards;
  }

  @override
  void dispose() {
    _pages.dispose();
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = AppScope.of(context).curriculumLanguage;
    final cards = _cards(lang);
    final isLast = _page == cards.length - 1;
    final color = Subject.religion.color;

    return Scaffold(
      appBar: AppBar(title: Text('${WeekPhase.learn.emoji}  ${l.phaseLearn}')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: (_page + 1) / cards.length),
                      duration: const Duration(milliseconds: 350),
                      builder: (context, v, _) =>
                          LinearProgressIndicator(value: v, minHeight: 10, color: color),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: cards.length,
                    onPageChanged: (i) {
                      AppScope.servicesOf(context).speech.stop();
                      setState(() => _page = i);
                    },
                    itemBuilder: (context, i) => _LearnCardView(
                      key: Key('learnCard_$i'),
                      card: cards[i],
                      weekEmoji: widget.week.emoji,
                      onSpeak: () =>
                          AppScope.servicesOf(context).speech
                              .speak(cards[i].speech, language: lang),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: Row(
                    children: [
                      if (_page > 0)
                        IconButton.filledTonal(
                          onPressed: () => _pages.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                          ),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                      const Spacer(),
                      FilledButton.icon(
                        key: const Key('learnNext'),
                        style: FilledButton.styleFrom(
                          backgroundColor: color,
                          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                        ),
                        onPressed: () {
                          if (isLast) {
                            AppScope.servicesOf(context).audio.playEffect(SoundEffect.reward);
                            Navigator.of(context).pop(true);
                          } else {
                            _pages.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                            );
                          }
                        },
                        icon: Icon(isLast ? Icons.check_rounded : Icons.arrow_forward_rounded),
                        label: Text(
                          isLast ? l.finish : l.next,
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LearnCardView extends StatelessWidget {
  const _LearnCardView({
    super.key,
    required this.card,
    required this.weekEmoji,
    required this.onSpeak,
  });

  final _LearnCard card;
  final String weekEmoji;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: PopIn(
        child: Card(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                if (card.heading != null)
                  Text(
                    card.heading!,
                    textAlign: TextAlign.center,
                    style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                const SizedBox(height: 12),
                Bobbing(child: Text(card.emoji ?? weekEmoji, style: const TextStyle(fontSize: 56))),
                const SizedBox(height: 12),
                if (card.term != null)
                  Text(
                    card.term!,
                    textAlign: TextAlign.center,
                    style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
                  ),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    child: Text(
                      card.body,
                      textAlign: TextAlign.center,
                      style: text.titleLarge?.copyWith(height: 1.4),
                    ),
                  ),
                ),
                IconButton.filled(
                  key: const Key('speakCard'),
                  iconSize: 30,
                  onPressed: onSpeak,
                  icon: const Icon(Icons.volume_up_rounded),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Selbstüberprüfung: "Ich kann …" – the child rates each goal.
class SelfCheckScreen extends StatefulWidget {
  const SelfCheckScreen({super.key, required this.week});

  final WeekTopic week;

  @override
  State<SelfCheckScreen> createState() => _SelfCheckScreenState();
}

class _SelfCheckScreenState extends State<SelfCheckScreen> {
  late final List<SelfRating?> _ratings = List.filled(
    widget.week.goals.isEmpty ? 1 : widget.week.goals.length,
    null,
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = AppScope.of(context).curriculumLanguage;
    final goals = widget.week.goals.isEmpty ? [widget.week.title] : widget.week.goals;
    final color = Subject.religion.color;
    final complete = !_ratings.contains(null);

    return Scaffold(
      appBar: AppBar(title: Text('${WeekPhase.check.emoji}  ${l.selfCheckTitle}')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final (i, g) in goals.indexed)
                  PopIn(
                    delay: Duration(milliseconds: 100 * i),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text(
                              g.resolve(lang),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                for (final r in SelfRating.values)
                                  Expanded(
                                    child: Squishy(
                                      key: Key('rate_${i}_${r.name}'),
                                      onTap: () => setState(() => _ratings[i] = r),
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: _ratings[i] == r
                                              ? color.withValues(alpha: 0.25)
                                              : Colors.transparent,
                                          border: Border.all(
                                            color: _ratings[i] == r ? color : Colors.transparent,
                                            width: 3,
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            AnimatedScale(
                                              scale: _ratings[i] == r ? 1.25 : 1,
                                              duration: const Duration(milliseconds: 200),
                                              child: Text(
                                                r.emoji,
                                                style: const TextStyle(fontSize: 36),
                                              ),
                                            ),
                                            Text(
                                              switch (r) {
                                                SelfRating.yes => l.selfCheckYes,
                                                SelfRating.some => l.selfCheckSome,
                                                SelfRating.no => l.selfCheckNo,
                                              },
                                              textAlign: TextAlign.center,
                                              maxLines: 2,
                                              style: const TextStyle(fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                FilledButton(
                  key: const Key('selfCheckDone'),
                  style: FilledButton.styleFrom(
                    backgroundColor: color,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: complete
                      ? () => Navigator.of(context).pop(_ratings.cast<SelfRating>())
                      : null,
                  child: Text(l.selfCheckSave, style: const TextStyle(fontSize: 18)),
                ),
                if (complete && _ratings.contains(SelfRating.no))
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text('💡 ${l.goalAlmost}', textAlign: TextAlign.center),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
