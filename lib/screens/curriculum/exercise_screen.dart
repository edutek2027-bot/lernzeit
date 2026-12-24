import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_scope.dart';
import '../../core/theme.dart';
import '../../data/progress_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/curriculum.dart';
import '../../models/exercise_session.dart';
import '../../models/lang_text.dart';
import '../../services/audio_service.dart';
import '../../widgets/new_badges_dialog.dart';
import '../../widgets/star_row.dart';
import '../../widgets/mascot.dart';

/// The Übungen of a Wochenthema: multiple choice, true/false and matching,
/// each with immediate feedback; stars at the end and a round with only the
/// mistakes.
class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key, required this.week, this.exercises, this.random});

  final WeekTopic week;

  /// A subset (practising mistakes); defaults to all exercises of the week.
  final List<Exercise>? exercises;
  final Random? random;

  bool get isFullRound => exercises == null;

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  late final ExerciseSession _session = ExerciseSession(widget.exercises ?? widget.week.exercises);
  late final Random _random = widget.random ?? Random();
  MatchingState? _matching;
  int? _chosenOption;
  bool? _chosenTruth;
  bool _matchWrongHint = false;
  bool _showResult = false;

  static const _tts = {'de': 'de-DE', 'tr': 'tr-TR', 'en': 'en-US'};

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  void _prepare() {
    final e = _session.current;
    _matching = e is MatchingExercise ? MatchingState(e, random: _random) : null;
    _chosenOption = null;
    _chosenTruth = null;
    _matchWrongHint = false;
  }

  String get _lang => AppScope.read(context).curriculumLanguage;

  void _feedback(bool correct) {
    final services = AppScope.servicesOf(context);
    services.audio.playEffect(correct ? SoundEffect.correct : SoundEffect.tryAgain);
    if (correct) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
  }

  void _answer(bool correct) {
    if (_session.answered) return;
    setState(() => _session.answer(correct));
    _feedback(correct);
  }

  void _readAloud() {
    final state = AppScope.read(context);
    if (!state.soundEnabled) return;
    final e = _session.current;
    final LangText text = switch (e) {
      MultipleChoiceExercise() => e.prompt,
      TrueFalseExercise() => e.statement,
      MatchingExercise() => e.prompt,
    };
    final lang = text.has(_lang) ? _lang : 'de';
    AppScope.speechOf(context).speak(text.resolve(lang), language: _tts[lang]!);
  }

  Future<void> _next() async {
    if (_session.next()) {
      setState(_prepare);
      return;
    }
    await _finish();
  }

  Future<void> _finish() async {
    final services = AppScope.servicesOf(context);
    for (final e in _session.exercises) {
      if (_session.resultOf(e) ?? false) {
        await services.progress.recordCompletion(
          ProgressType.exercise,
          '${widget.week.id}:${e.id}',
          stars: 0,
        );
      }
    }
    if (widget.isFullRound) {
      await services.progress.recordCompletion(
        ProgressType.weekExercises,
        widget.week.id,
        stars: _session.stars,
      );
    }
    if (_session.stars > 0) services.audio.playEffect(SoundEffect.reward);
    if (!mounted) return;
    setState(() => _showResult = true);
    await checkAndCelebrateBadges(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _showResult ? l.exercisesTitle : l.exerciseProgress(_session.index + 1, _session.total),
        ),
        actions: [
          if (!_showResult)
            IconButton(
              tooltip: l.listen,
              icon: const Icon(Icons.volume_up_rounded),
              onPressed: _readAloud,
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: _showResult ? _result(context) : _exercise(context),
          ),
        ),
      ),
    );
  }

  Widget _exercise(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = AppScope.of(context).curriculumLanguage;
    final e = _session.current;
    final progress = (_session.index + (_session.answered ? 1 : 0)) / _session.total;
    // Feedback and "Weiter" sit below the scrolling task, always visible.
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(value: progress, minHeight: 8),
              ),
              const SizedBox(height: 16),
              switch (e) {
                MultipleChoiceExercise() => _multipleChoice(e, lang),
                TrueFalseExercise() => _trueFalse(e, lang, l),
                MatchingExercise() => _matchingView(e, lang, l),
              },
            ],
          ),
        ),
        if (_session.answered)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _FeedbackPanel(
                  correct: _session.resultOf(e)!,
                  correctAnswer: switch (e) {
                    MultipleChoiceExercise() => e.options[e.correct].resolve(lang),
                    TrueFalseExercise() => e.correct ? l.trueLabel : l.falseLabel,
                    MatchingExercise() => null,
                  },
                  explanation: e.explanation?.resolve(lang),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  key: const Key('exerciseNext'),
                  onPressed: _next,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  icon: Icon(_session.isLast ? Icons.flag_rounded : Icons.arrow_forward_rounded),
                  label: Text(_session.isLast ? l.finish : l.next),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _promptCard(String text) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.4), width: 2),
      ),
      child: Text(
        text,
        key: const Key('exercisePrompt'),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.3),
      ),
    );
  }

  Widget _choiceButton({
    required Key key,
    required String label,
    required VoidCallback onTap,
    Color? highlight,
    double fontSize = 19,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: FilledButton(
        key: key,
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: highlight ?? scheme.surface,
          foregroundColor: highlight == null ? scheme.onSurface : Colors.white,
          side: BorderSide(color: highlight ?? scheme.outlineVariant, width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _multipleChoice(MultipleChoiceExercise e, String lang) {
    Color? colorFor(int i) {
      if (!_session.answered) return null;
      if (i == e.correct) return LernzeitTheme.success;
      if (i == _chosenOption) return LernzeitTheme.error;
      return null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _promptCard(e.prompt.resolve(lang)),
        const SizedBox(height: 16),
        for (final i in _session.optionOrder(e))
          _choiceButton(
            key: Key('option_$i'),
            label: e.options[i].resolve(lang),
            highlight: colorFor(i),
            onTap: () {
              if (_session.answered) return;
              _chosenOption = i;
              _answer(i == e.correct);
            },
          ),
      ],
    );
  }

  Widget _trueFalse(TrueFalseExercise e, String lang, AppLocalizations l) {
    Color? colorFor(bool value) {
      if (!_session.answered) return null;
      if (value == e.correct) return LernzeitTheme.success;
      if (value == _chosenTruth) return LernzeitTheme.error;
      return null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _promptCard(e.statement.resolve(lang)),
        const SizedBox(height: 16),
        Row(
          children: [
            for (final value in [true, false]) ...[
              if (!value) const SizedBox(width: 12),
              Expanded(
                child: _choiceButton(
                  key: Key(value ? 'answerTrue' : 'answerFalse'),
                  label: '${value ? '✔' : '✘'}  ${value ? l.trueLabel : l.falseLabel}',
                  fontSize: 22,
                  highlight: colorFor(value),
                  onTap: () {
                    if (_session.answered) return;
                    _chosenTruth = value;
                    _answer(value == e.correct);
                  },
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _matchingView(MatchingExercise e, String lang, AppLocalizations l) {
    final m = _matching!;
    final scheme = Theme.of(context).colorScheme;

    Color? leftColor(int pair) {
      if (m.matched.contains(pair)) return LernzeitTheme.success;
      if (m.selectedLeft == pair) return scheme.primary;
      return null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _promptCard(e.prompt.resolve(lang)),
        const SizedBox(height: 8),
        Text(l.matchingHint, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < e.pairs.length; i++)
                    _choiceButton(
                      key: Key('left_$i'),
                      label: e.pairs[i].left.resolve(lang),
                      highlight: leftColor(i),
                      onTap: () => setState(() {
                        m.tapLeft(i);
                        _matchWrongHint = false;
                      }),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var slot = 0; slot < m.rightOrder.length; slot++)
                    _choiceButton(
                      key: Key('right_$slot'),
                      label: e.pairs[m.rightOrder[slot]].right.resolve(lang),
                      highlight: m.matched.contains(m.rightOrder[slot])
                          ? LernzeitTheme.success
                          : null,
                      onTap: () => _tapRight(slot),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (_matchWrongHint && !_session.answered)
          Text(
            l.matchingWrongPair,
            key: const Key('matchingWrong'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: LernzeitTheme.error, fontWeight: FontWeight.w700),
          ),
      ],
    );
  }

  void _tapRight(int slot) {
    final m = _matching!;
    final result = m.tapRight(slot);
    if (result == MatchResult.ignored) return;
    setState(() => _matchWrongHint = result == MatchResult.wrong);
    if (result == MatchResult.wrong) {
      AppScope.servicesOf(context).audio.playEffect(SoundEffect.tryAgain);
    } else if (m.isComplete) {
      _answer(m.solvedWithoutMistakes);
    } else {
      AppScope.servicesOf(context).audio.playEffect(SoundEffect.correct);
    }
  }

  Widget _result(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final stars = _session.stars;
    final mistakes = _session.mistakes;
    final title = switch (stars) {
      3 => l.resultGreat,
      >= 1 => l.resultGood,
      _ => l.resultTryAgain,
    };
    return ListView(
      key: const Key('exerciseResult'),
      padding: const EdgeInsets.all(24),
      children: [
        Center(child: Mascot(size: 120, mood: Mascot.forStars(stars))),
        Text(
          title,
          textAlign: TextAlign.center,
          style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Center(child: StarRow(filled: stars, size: 52)),
        const SizedBox(height: 8),
        Text(
          l.resultScore(_session.correctCount, _session.total),
          textAlign: TextAlign.center,
          style: text.titleLarge,
        ),
        const SizedBox(height: 28),
        if (mistakes.isNotEmpty)
          FilledButton.icon(
            key: const Key('retryMistakes'),
            icon: const Icon(Icons.replay_rounded),
            label: Text(l.retryMistakes),
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => ExerciseScreen(week: widget.week, exercises: mistakes),
              ),
            ),
          ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const Key('backToWeek'),
          icon: const Icon(Icons.arrow_back_rounded),
          label: Text(l.backToWeek),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _FeedbackPanel extends StatelessWidget {
  const _FeedbackPanel({required this.correct, this.correctAnswer, this.explanation});

  final bool correct;
  final String? correctAnswer;
  final String? explanation;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final color = correct ? LernzeitTheme.success : LernzeitTheme.error;
    return Semantics(
      liveRegion: true,
      child: Container(
        key: const Key('exerciseFeedback'),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Mascot(size: 52, mood: correct ? MascotMood.cheer : MascotMood.encourage),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    correct
                        ? '🎉 ${l.feedbackCorrect}'
                        : (correctAnswer == null
                              ? '💪 ${l.resultTryAgain}'
                              : '💪 ${l.feedbackWrong(correctAnswer!)}'),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color),
                  ),
                  if (explanation != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      explanation!,
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
