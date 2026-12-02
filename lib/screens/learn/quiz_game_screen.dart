import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/app_scope.dart';
import '../../l10n/app_localizations.dart';
import '../../models/curriculum.dart';
import '../../models/week_plan.dart';
import '../../services/audio_service.dart';
import '../../services/speech_service.dart';
import '../../widgets/playful.dart';

/// A quiz game in the style of classroom quiz shows: a countdown per
/// question, big coloured answer tiles, points for speed, a streak – and
/// at the end "Lernziel erreicht!" when at least 70 % were right.
/// Pops with the finished [QuizGame].
class QuizGameScreen extends StatefulWidget {
  const QuizGameScreen({super.key, required this.week, this.random});

  final WeekTopic week;
  final Random? random;

  @override
  State<QuizGameScreen> createState() => _QuizGameScreenState();
}

enum _Stage { ready, question, feedback, result }

class _QuizGameScreenState extends State<QuizGameScreen> with SingleTickerProviderStateMixin {
  late final Random _random = widget.random ?? Random();
  late QuizGame _game = _newGame();
  late final AnimationController _timer =
      AnimationController(vsync: this, duration: QuizGame.timePerQuestion)..addStatusListener((s) {
        if (s == AnimationStatus.completed && _stage == _Stage.question) _answer(null);
      });
  late SpeechService _speech;
  late AudioService _audio;

  _Stage _stage = _Stage.ready;
  List<int> _order = const [];
  int? _chosen;
  bool _lastCorrect = false;
  int _lastGained = 0;

  static const _tileColors = [
    Color(0xFFE21B3C),
    Color(0xFF1368CE),
    Color(0xFFD89E00),
    Color(0xFF26890C),
  ];
  static const _tileShapes = ['▲', '◆', '●', '■'];

  QuizGame _newGame() {
    final questions = QuizBuilder.build(widget.week, random: widget.random);
    return QuizGame(
      questions.isEmpty
          ? [TrueFalseExercise(id: 'fallback', statement: widget.week.title, correct: true)]
          : questions,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final services = AppScope.servicesOf(context);
    _speech = services.speech;
    _audio = services.audio;
  }

  @override
  void dispose() {
    _timer.dispose();
    _speech.stop();
    super.dispose();
  }

  void _start() {
    final q = _game.current;
    _order = switch (q) {
      MultipleChoiceExercise(:final options) => List.generate(
        options.length,
        (i) => i,
      )..shuffle(_random),
      _ => const [0, 1],
    };
    setState(() {
      _stage = _Stage.question;
      _chosen = null;
    });
    _timer.forward(from: 0);
  }

  /// [choice]: index into the options (MC) or 0 = true / 1 = false (TF);
  /// null when time ran out.
  void _answer(int? choice) {
    if (_stage != _Stage.question) return;
    _timer.stop();
    final q = _game.current;
    final correct = switch (q) {
      MultipleChoiceExercise(correct: final c) => choice == c,
      TrueFalseExercise(correct: final c) => choice != null && (choice == 0) == c,
      _ => false,
    };
    final elapsed = QuizGame.timePerQuestion * _timer.value;
    _lastGained = _game.answer(correct: correct, elapsed: elapsed);
    _lastCorrect = correct;
    _audio.playEffect(correct ? SoundEffect.correct : SoundEffect.tryAgain);
    setState(() {
      _chosen = choice;
      _stage = _Stage.feedback;
    });
  }

  void _next() {
    if (_game.next()) {
      _start();
    } else {
      if (_game.goalReached) _audio.playEffect(SoundEffect.reward);
      setState(() => _stage = _Stage.result);
    }
  }

  void _restart() {
    setState(() {
      _game = _newGame();
      _stage = _Stage.ready;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = AppScope.of(context).curriculumLanguage;
    return Scaffold(
      backgroundColor: const Color(0xFF46178F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text('${WeekPhase.quiz.emoji}  ${l.phaseQuiz}'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(_game.isFinished ? _game : null),
        ),
        actions: [
          if (_stage != _Stage.ready)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: TweenAnimationBuilder<int>(
                  tween: IntTween(end: _game.points),
                  duration: const Duration(milliseconds: 600),
                  builder: (context, v, _) => Text(
                    l.quizPoints(v),
                    key: const Key('quizPoints'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: switch (_stage) {
                _Stage.ready => _ready(l),
                _Stage.question || _Stage.feedback => _question(l, lang),
                _Stage.result => _result(l),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _ready(AppLocalizations l) => Column(
    key: const ValueKey('ready'),
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Bobbing(height: 10, child: Text(widget.week.emoji, style: const TextStyle(fontSize: 96))),
      const SizedBox(height: 16),
      Text(
        l.quizGetReady,
        style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: 32),
      Squishy(
        key: const Key('quizStart'),
        onTap: _start,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 18),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(40)),
          child: Text(
            l.startButton,
            style: const TextStyle(
              color: Color(0xFF46178F),
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    ],
  );

  Widget _question(AppLocalizations l, String lang) {
    final q = _game.current;
    final prompt = switch (q) {
      MultipleChoiceExercise(:final prompt) => prompt.resolve(lang),
      TrueFalseExercise(:final statement) => statement.resolve(lang),
      _ => '',
    };
    final labels = switch (q) {
      MultipleChoiceExercise(:final options) => [for (final i in _order) options[i].resolve(lang)],
      _ => [l.trueLabel, l.falseLabel],
    };
    final correctIndex = switch (q) {
      MultipleChoiceExercise(correct: final c) => c,
      TrueFalseExercise(correct: final c) => c ? 0 : 1,
      _ => -1,
    };
    final feedback = _stage == _Stage.feedback;

    return Padding(
      key: ValueKey('q${_game.index}'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                l.quizQuestionOf(_game.index + 1, _game.questions.length),
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(width: 12),
              const Spacer(),
              if (_game.streak >= 2)
                Flexible(
                  child: PopIn(
                    child: Text(
                      '🔥 ${l.quizStreak(_game.streak)}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    prompt,
                    key: const Key('quizPrompt'),
                    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.volume_up_rounded),
                  onPressed: () => _speech.speak(prompt, language: lang),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: 64,
            height: 64,
            child: AnimatedBuilder(
              animation: _timer,
              builder: (context, _) {
                final left = (QuizGame.timePerQuestion.inSeconds * (1 - _timer.value)).ceil();
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: 1 - _timer.value,
                      strokeWidth: 7,
                      color: left <= 5 ? const Color(0xFFFF6B6B) : Colors.white,
                      backgroundColor: Colors.white24,
                    ),
                    Text(
                      '$left',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: GridView.count(
              crossAxisCount: labels.length > 2 ? 2 : 1,
              childAspectRatio: labels.length > 2 ? 1.5 : 4,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final (slot, label) in labels.indexed)
                  _AnswerTile(
                    key: Key('answer_$slot'),
                    color: _tileColors[slot % 4],
                    shape: _tileShapes[slot % 4],
                    label: label,
                    // In feedback, dim wrong tiles and mark the right one.
                    state: !feedback
                        ? _TileState.open
                        : (_optionIndex(slot) == correctIndex
                              ? _TileState.right
                              : (_optionIndex(slot) == _chosen
                                    ? _TileState.chosenWrong
                                    : _TileState.dim)),
                    onTap: feedback ? null : () => _answer(_optionIndex(slot)),
                  ),
              ],
            ),
          ),
          if (feedback) ...[
            const SizedBox(height: 8),
            PopIn(
              child: Text(
                _lastCorrect
                    ? '✅ ${l.quizCorrect}  +$_lastGained'
                    : (_chosen == null ? '⏰ ${l.quizTimeUp}' : '❌ ${l.quizWrong}'),
                key: const Key('quizFeedback'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            if (q.explanation != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  q.explanation!.resolve(lang),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            const SizedBox(height: 10),
            FilledButton(
              key: const Key('quizNext'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF46178F),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
              ),
              onPressed: _next,
              child: Text(
                l.next,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Slot on screen → option index (MC is shuffled; TF is 0 = true, 1 = false).
  int _optionIndex(int slot) => _game.current is MultipleChoiceExercise ? _order[slot] : slot;

  Widget _result(AppLocalizations l) {
    final reached = _game.goalReached;
    return Confetti(
      key: const ValueKey('result'),
      active: reached,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Bobbing(
              height: 10,
              child: Text(reached ? '🏆' : '💪', style: const TextStyle(fontSize: 96)),
            ),
            const SizedBox(height: 8),
            Text(
              reached ? l.goalReached : l.quizScore(_game.correctCount, _game.questions.length),
              key: const Key('quizResult'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text('⭐' * _game.stars, style: const TextStyle(fontSize: 36)),
            Text(
              l.quizPoints(_game.points),
              style: const TextStyle(color: Colors.white, fontSize: 20),
            ),
            if (reached)
              Text(
                l.quizScore(_game.correctCount, _game.questions.length),
                style: const TextStyle(color: Colors.white70),
              )
            else
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  l.goalAlmost,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                OutlinedButton(
                  key: const Key('quizAgain'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white),
                  ),
                  onPressed: _restart,
                  child: Text(l.quizAgain),
                ),
                FilledButton(
                  key: const Key('quizDone'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF46178F),
                  ),
                  onPressed: () => Navigator.of(context).pop(_game),
                  child: Text(l.finish),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum _TileState { open, right, chosenWrong, dim }

class _AnswerTile extends StatelessWidget {
  const _AnswerTile({
    super.key,
    required this.color,
    required this.shape,
    required this.label,
    required this.state,
    this.onTap,
  });

  final Color color;
  final String shape;
  final String label;
  final _TileState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final opacity = state == _TileState.dim ? 0.35 : 1.0;
    return Squishy(
      onTap: onTap,
      child: AnimatedOpacity(
        opacity: opacity,
        duration: const Duration(milliseconds: 250),
        child: AnimatedScale(
          scale: state == _TileState.right ? 1.04 : 1,
          duration: const Duration(milliseconds: 250),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(18),
              border: state == _TileState.right ? Border.all(color: Colors.white, width: 4) : null,
            ),
            child: Row(
              children: [
                Text(shape, style: const TextStyle(color: Colors.white, fontSize: 24)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (state == _TileState.right) const Text('✅', style: TextStyle(fontSize: 22)),
                if (state == _TileState.chosenWrong)
                  const Text('❌', style: TextStyle(fontSize: 22)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
