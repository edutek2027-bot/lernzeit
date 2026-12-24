import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/app_scope.dart';
import '../../core/theme.dart';
import '../../data/progress_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/memory_game.dart';
import '../../models/word_pack.dart';
import '../../services/audio_service.dart';
import '../../widgets/new_badges_dialog.dart';
import '../../widgets/star_row.dart';
import 'memory_pack_screen.dart';
import '../../widgets/mascot.dart';

/// The memory board: picture cards and word cards. Each flip pronounces the
/// word; two matching cards stay open, others turn back after a moment.
class MemoryGameScreen extends StatefulWidget {
  const MemoryGameScreen({
    super.key,
    required this.pack,
    required this.grid,
    this.random,
    this.mismatchDelay = const Duration(milliseconds: 1100),
  });

  final WordPack pack;
  final MemoryGrid grid;
  final math.Random? random;
  final Duration mismatchDelay;

  @override
  State<MemoryGameScreen> createState() => _MemoryGameScreenState();
}

class _MemoryGameScreenState extends State<MemoryGameScreen> {
  late MemoryGame _game;
  final _stopwatch = Stopwatch();
  Timer? _ticker;
  Timer? _hideTimer;
  bool _finished = false;
  late final _pronunciation = AppScope.servicesOf(context).pronunciation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pronunciation; // resolve while the widget is active, for dispose()
  }

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  void _newGame() {
    _game = MemoryGame(words: widget.pack.words, grid: widget.grid, random: widget.random);
    _finished = false;
    _stopwatch
      ..reset()
      ..start();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _hideTimer?.cancel();
    _pronunciation.stop();
    super.dispose();
  }

  void _flip(int index) {
    final services = AppScope.servicesOf(context);
    final state = AppScope.read(context);
    final result = _game.flip(index);
    if (result == FlipResult.ignored) return;
    setState(() {});

    if (state.soundEnabled) {
      services.pronunciation.say(_game.cards[index].word, state.wordLanguage);
    }
    switch (result) {
      case FlipResult.match:
        services.audio.playEffect(SoundEffect.correct);
        if (_game.isComplete) _finish();
      case FlipResult.mismatch:
        _hideTimer = Timer(widget.mismatchDelay, () {
          if (!mounted) return;
          setState(_game.hideMismatch);
        });
      case FlipResult.first:
      case FlipResult.ignored:
        break;
    }
  }

  Future<void> _finish() async {
    if (_finished) return;
    _finished = true;
    _stopwatch.stop();
    _ticker?.cancel();
    final services = AppScope.servicesOf(context);
    final stars = _game.stars;
    await services.progress.recordCompletion(
      ProgressType.wordPack,
      MemoryPackScreen.progressId(widget.pack.id, widget.grid),
      stars: stars,
      timeMs: _stopwatch.elapsedMilliseconds,
    );
    services.audio.playEffect(SoundEffect.reward);
    if (!mounted) return;
    await _showResult(stars);
  }

  Future<void> _showResult(int stars) async {
    final l = AppLocalizations.of(context);
    final again = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        key: const Key('memoryResult'),
        title: Text('🎉 ${l.memoryWellDone}', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Mascot(size: 90, mood: Mascot.forStars(stars)),
            const SizedBox(height: 8),
            StarRow(filled: stars, size: 48),
            const SizedBox(height: 8),
            Text(
              l.memoryResult(_game.moves, _stopwatch.elapsed.inSeconds),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.memoryBackToPacks),
          ),
          FilledButton(
            key: const Key('memoryPlayAgain'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.playAgain),
          ),
        ],
      ),
    );
    if (!mounted) return;
    await checkAndCelebrateBadges(context);
    if (!mounted) return;
    if (again ?? false) {
      setState(_newGame);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final ui = Localizations.localeOf(context).languageCode;
    final target = state.wordLanguage;
    final text = Theme.of(context).textTheme;
    final seconds = _stopwatch.elapsed.inSeconds;
    return Scaffold(
      appBar: AppBar(title: Text(widget.pack.title.resolve(ui))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                children: [
                  Text(l.memoryHowTo, textAlign: TextAlign.center, style: text.titleMedium),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      spacing: 16,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _Stat(icon: Icons.touch_app_rounded, label: l.memoryMoves(_game.moves)),
                        _Stat(
                          icon: Icons.favorite_rounded,
                          label: l.memoryPairs(_game.matchedPairs, widget.grid.pairs),
                        ),
                        _Stat(
                          icon: Icons.timer_rounded,
                          label: '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        const gap = 10.0;
                        final cols = widget.grid.columns, rows = widget.grid.rows;
                        final w = (box.maxWidth - gap * (cols - 1)) / cols;
                        final h = (box.maxHeight - gap * (rows - 1)) / rows;
                        // Cards fill the screen without scrolling.
                        return GridView.count(
                          crossAxisCount: cols,
                          mainAxisSpacing: gap,
                          crossAxisSpacing: gap,
                          childAspectRatio: w / h,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            for (var i = 0; i < _game.cards.length; i++)
                              _FlipCard(
                                key: Key('card_$i'),
                                card: _game.cards[i],
                                color: widget.pack.color,
                                word: _game.cards[i].word.inLanguage(target),
                                translation: ui == target
                                    ? null
                                    : _game.cards[i].word.inLanguage(ui),
                                onTap: () => _flip(i),
                              ),
                          ],
                        );
                      },
                    ),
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

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    ],
  );
}

/// A card that turns over in 3D when [MemoryCard.faceUp] changes.
class _FlipCard extends StatelessWidget {
  const _FlipCard({
    super.key,
    required this.card,
    required this.color,
    required this.word,
    required this.translation,
    required this.onTap,
  });

  final MemoryCard card;
  final Color color;
  final String word;
  final String? translation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final open = card.faceUp || card.matched;
    return Semantics(
      button: true,
      label: open ? word : '?',
      child: GestureDetector(
        onTap: onTap,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: open ? math.pi : 0),
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeInOut,
          builder: (context, angle, _) {
            final showFront = angle > math.pi / 2;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY(angle),
              child: showFront
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(math.pi),
                      child: _front(context),
                    )
                  : _back(),
            );
          },
        ),
      ),
    );
  }

  Widget _back() => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [color, Color.lerp(color, Colors.black, 0.3)!],
      ),
      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
    ),
    child: const Center(
      child: Text(
        '?',
        style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900),
      ),
    ),
  );

  Widget _front(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final matched = card.matched;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: matched ? LernzeitTheme.success.withValues(alpha: 0.15) : scheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: matched ? LernzeitTheme.success : scheme.outlineVariant,
          width: matched ? 3 : 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: card.face == MemoryFace.picture
            ? FittedBox(child: Text(card.word.emoji ?? '❓', style: const TextStyle(fontSize: 64)))
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        word,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  if (matched && translation != null)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        translation!,
                        style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
