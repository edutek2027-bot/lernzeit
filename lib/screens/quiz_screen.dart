import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../content/question_bank.dart';
import '../core/app_scope.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../models/question.dart';
import '../models/subject.dart';
import '../services/audio_service.dart';
import 'result_screen.dart';
import '../widgets/mascot.dart';
import '../widgets/syllable_text.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.subject, required this.level, this.bank});

  final Subject subject;
  final int level;

  /// Injectable for deterministic tests.
  final QuestionBank? bank;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<Question>? _questions;
  String? _languageCode;
  int _index = 0;
  int _correct = 0;
  int? _selected;

  static const _tts = {'de': 'de-DE', 'en': 'en-US', 'tr': 'tr-TR'};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final l = AppLocalizations.of(context);
    // (Re)build the round when first shown or when the language changes.
    if (_questions == null || _languageCode != l.localeName) {
      _languageCode = l.localeName;
      _questions = (widget.bank ?? QuestionBank()).build(
        subject: widget.subject,
        level: widget.level,
        l: l,
      );
      _index = 0;
      _correct = 0;
      _selected = null;
    }
  }

  Question get _question => _questions![_index];
  bool get _answered => _selected != null;
  bool get _isLast => _index == _questions!.length - 1;

  void _speak(String text, String language) {
    if (!AppScope.read(context).soundEnabled) return;
    AppScope.speechOf(context).speak(text, language: language);
  }

  void _readQuestion() {
    final q = _question;
    final ui = _tts[_languageCode!.split('_').first] ?? 'en-US';
    if (q.optionsAreVisual && q.speakText != null) {
      // "Which picture matches? – die Katze"
      _speak(q.prompt, ui);
      Future.delayed(const Duration(milliseconds: 1600), () {
        if (mounted) _speak(q.speakText!, q.speakLanguage ?? ui);
      });
      return;
    }
    final isEmojiOnly = q.visual != null && !RegExp(r'[A-Za-zÀ-ÿĞğİıŞş0-9]').hasMatch(q.visual!);
    final visual = (q.visual == null || isEmojiOnly) ? '' : '. ${q.visual!.replaceAll('?', '')}';
    _speak('${q.prompt}$visual', ui);
  }

  void _answer(int i) {
    if (_answered) return;
    final correct = _question.isCorrect(i);
    setState(() {
      _selected = i;
      if (correct) _correct++;
    });
    if (correct) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
    AppScope.servicesOf(context).audio
        .playEffect(correct ? SoundEffect.correct : SoundEffect.tryAgain);
    final q = _question;
    if (q.speakText != null) _speak(q.speakText!, q.speakLanguage ?? 'en-US');
  }

  Future<void> _next() async {
    if (!_isLast) {
      setState(() {
        _index++;
        _selected = null;
      });
      return;
    }
    final total = _questions!.length;
    final stars = QuestionBank.starsFor(_correct, total);
    final state = AppScope.read(context);
    final navigator = Navigator.of(context);
    final services = AppScope.servicesOf(context);
    await state.recordResult(widget.subject, widget.level, stars);
    if (stars > 0) services.audio.playEffect(SoundEffect.reward);
    final newBadges = await services.badges.evaluate();
    navigator.pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          subject: widget.subject,
          level: widget.level,
          correct: _correct,
          total: total,
          stars: stars,
          newBadges: newBadges,
        ),
      ),
    );
  }

  Future<bool> _confirmQuit() async {
    final l = AppLocalizations.of(context);
    final quit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.quitQuizTitle),
        content: Text(l.quitQuizText),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l.quit)),
          FilledButton(onPressed: () => Navigator.pop(context, false), child: Text(l.stay)),
        ],
      ),
    );
    return quit ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final q = _question;
    final total = _questions!.length;
    final text = Theme.of(context).textTheme;

    return PopScope(
      canPop: _index == 0 && !_answered,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await _confirmQuit()) navigator.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.questionProgress(_index + 1, total)),
          actions: [
            IconButton(
              tooltip: l.listen,
              icon: const Icon(Icons.volume_up_rounded),
              onPressed: _readQuestion,
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (_index + (_answered ? 1 : 0)) / total,
                  minHeight: 8,
                  color: widget.subject.color,
                ),
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(q.prompt, textAlign: TextAlign.center, style: text.titleLarge),
                  const SizedBox(height: 16),
                  if (q.visual != null && q.isWordQuestion && q.optionsAreVisual)
                    _WordCard(
                      question: q,
                      color: widget.subject.color,
                      onListen: () => _speak(q.speakText!, q.speakLanguage!),
                    )
                  else if (q.visual != null)
                    _Visual(text: q.visual!, color: widget.subject.color),
                  const SizedBox(height: 20),
                  _Options(
                    question: q,
                    selected: _selected,
                    onTap: _answer,
                    onListen: (i) => _speak(q.options[i], q.speakLanguage ?? 'de-DE'),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Feedback and "Weiter" stay at the bottom of the screen, so they
        // are visible right after choosing – no scrolling down.
        bottomNavigationBar: _answered
            ? SafeArea(
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Feedback(question: q, correct: q.isCorrect(_selected!)),
                          const SizedBox(height: 10),
                          FilledButton.icon(
                            key: const Key('nextButton'),
                            onPressed: _next,
                            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                            icon: Icon(_isLast ? Icons.flag_rounded : Icons.arrow_forward_rounded),
                            label: Text(_isLast ? l.finish : l.next),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

class _Visual extends StatelessWidget {
  const _Visual({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    Widget line(String value) {
      // Counting pictures must never wrap, otherwise "2 + 7" apples look like
      // "2 + 2" plus a second row. Shrink them to fit on one line instead.
      if (value.contains('🍎')) {
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, maxLines: 1, style: const TextStyle(fontSize: 40, height: 1.3)),
        );
      }
      final long = value.length > 40;
      return Text(
        value,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: long ? 22 : 44, fontWeight: FontWeight.w700, height: 1.3),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final l in text.split('\n')) line(l)],
      ),
    );
  }
}

/// The word to read for "Which picture matches?": in syllable colours
/// (German) and tappable – first-graders read it, then tap to hear it.
class _WordCard extends StatelessWidget {
  const _WordCard({required this.question, required this.color, required this.onListen});

  final Question question;
  final Color color;
  final VoidCallback onListen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final syllables = question.visualSyllables;
    return Column(
      children: [
        Material(
          color: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: BorderSide(color: color.withValues(alpha: 0.5), width: 3),
          ),
          child: InkWell(
            key: const Key('wordListen'),
            borderRadius: BorderRadius.circular(28),
            onTap: onListen,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
              child: Row(
                children: [
                  const SizedBox(width: 40),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: syllables != null
                          ? SyllableText(syllables, fontSize: 48)
                          : Text(
                              question.visual!,
                              style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800),
                            ),
                    ),
                  ),
                  Icon(Icons.volume_up_rounded, size: 40, color: color),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(l.tapWordToListen, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _Options extends StatelessWidget {
  const _Options({
    required this.question,
    required this.selected,
    required this.onTap,
    required this.onListen,
  });

  final Question question;
  final int? selected;
  final ValueChanged<int> onTap;

  /// Listen to word option [i] (vocabulary questions).
  final ValueChanged<int> onListen;

  Color? _background(int i) {
    if (selected == null) return null;
    if (question.isCorrect(i)) return LernzeitTheme.success;
    if (i == selected) return LernzeitTheme.error;
    return null;
  }

  Widget _button(BuildContext context, int i, {required double fontSize}) {
    final bg = _background(i);
    final scheme = Theme.of(context).colorScheme;
    return FilledButton(
      key: Key('option_$i'),
      onPressed: () => onTap(i),
      style: FilledButton.styleFrom(
        backgroundColor: bg ?? scheme.surface,
        foregroundColor: bg == null ? scheme.onSurface : Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        side: BorderSide(color: bg ?? scheme.outlineVariant, width: 2),
      ),
      child: question.isWordQuestion && !question.optionsAreVisual
          ? _wordOption(i, fontSize, bg)
          : Text(
              question.options[i],
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700),
            ),
    );
  }

  /// A word answer in syllable colours with its own speaker button, so the
  /// child can listen to every word before choosing.
  Widget _wordOption(int i, double fontSize, Color? bg) {
    final syllables = question.optionSyllables?[i];
    return Row(
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: syllables != null
                ? SyllableText(
                    syllables,
                    fontSize: fontSize,
                    plainColor: bg == null ? null : Colors.white,
                  )
                : Text(
                    question.options[i],
                    style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700),
                  ),
          ),
        ),
        IconButton(
          key: Key('optionListen_$i'),
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.volume_up_rounded),
          onPressed: () => onListen(i),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = question.options.length;
    final shortOptions = question.optionsAreVisual || question.options.every((o) => o.length <= 14);
    if (shortOptions) {
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: question.optionsAreVisual ? 1.4 : 2.2,
        children: [
          for (var i = 0; i < count; i++)
            _button(context, i, fontSize: question.optionsAreVisual ? 64 : 24),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < count; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _button(context, i, fontSize: 18),
          ),
      ],
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.question, required this.correct});

  final Question question;
  final bool correct;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final color = correct ? LernzeitTheme.success : LernzeitTheme.error;
    return Semantics(
      liveRegion: true,
      child: Container(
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
                        : '💪 ${l.feedbackWrong(question.correctAnswer)}',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: color),
                  ),
                  if (question.explanation != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      question.explanation!,
                      maxLines: 4,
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
