import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/app_scope.dart';
import '../../data/progress_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/letters.dart';
import '../../models/strokes.dart';
import '../../services/audio_service.dart';
import '../../widgets/playful.dart';
import '../curriculum/worksheet_screen.dart' show shareOrCopy;
import 'lernstand_screen.dart';
import '../../widgets/mascot.dart';

/// The bundled letter course for Volksschule 1 (German).
const letterCourseAsset = 'assets/content/letters/de-vs1.json';

/// Decodes the bytes here: [AssetBundle.loadString] moves files over 50 KB
/// to an isolate, which is slower for this size (and hangs widget tests).
Future<LetterCourse> loadLetterCourse(AssetBundle bundle) async {
  final bytes = await bundle.load(letterCourseAsset);
  final text = utf8.decode(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
  return LetterCourse.fromJson((jsonDecode(text) as Map).cast<String, Object?>());
}

const _tts = 'de-DE';
const _syllableColors = [Color(0xFF1E63D6), Color(0xFFD62E2E)];

void _say(BuildContext context, String text) =>
    AppScope.speechOf(context).speak(text, language: _tts);

/// Stars for a station from the number of mistakes.
int _stars(int mistakes) => mistakes == 0 ? 3 : (mistakes <= 2 ? 2 : 1);

/// A word in syllable colours (blue/red), as in the Silbenmethode.
class SyllableWord extends StatelessWidget {
  const SyllableWord(this.word, {super.key, this.size = 56});

  final LetterWord word;
  final double size;

  @override
  Widget build(BuildContext context) {
    final parts = word.syllables;
    return Text.rich(
      TextSpan(
        children: [
          for (var i = 0; i < parts.length; i++)
            TextSpan(
              text: parts[i],
              style: TextStyle(color: _syllableColors[i % 2]),
            ),
        ],
      ),
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: size, fontWeight: FontWeight.w800, letterSpacing: 2),
    );
  }
}

/// A word with its first letter(s) highlighted ("U" in Uhu).
class _AnlautWord extends StatelessWidget {
  const _AnlautWord(this.word, this.unit, {this.size = 40});

  final String word;
  final LetterUnit unit;
  final double size;

  @override
  Widget build(BuildContext context) {
    // Highlight where the sound is: at the start (Uhu) or inside (Biene).
    final at = word.toLowerCase().indexOf(unit.lower);
    final start = at < 0 ? 0 : at;
    final end = at < 0 ? 1 : at + unit.lower.length;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: word.substring(0, start)),
          TextSpan(
            text: word.substring(start, end),
            style: const TextStyle(color: Color(0xFFD62E2E)),
          ),
          TextSpan(text: word.substring(end)),
        ],
      ),
      style: TextStyle(fontSize: size, fontWeight: FontWeight.w800),
    );
  }
}

// ===========================================================================
// Map of all letters
// ===========================================================================

class LetterMapScreen extends StatefulWidget {
  const LetterMapScreen({super.key});

  @override
  State<LetterMapScreen> createState() => _LetterMapScreenState();
}

class _LetterMapScreenState extends State<LetterMapScreen> {
  Future<(LetterCourse, Map<String, ProgressEntry>)>? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load();
  }

  Future<(LetterCourse, Map<String, ProgressEntry>)> _load() async {
    final course = await loadLetterCourse(DefaultAssetBundle.of(context));
    if (!mounted) return (course, <String, ProgressEntry>{});
    final progress = await AppScope.servicesOf(context).progress.all(ProgressType.letterStation);
    return (course, progress);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('🔤  ${l.letterJourney}'),
        actions: [
          FutureBuilder(
            future: _data,
            builder: (context, snapshot) => snapshot.data == null
                ? const SizedBox.shrink()
                : IconButton(
                    key: const Key('lernstandButton'),
                    tooltip: l.lernstandTitle,
                    icon: const Text('📒', style: TextStyle(fontSize: 24)),
                    onPressed: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => LernstandScreen(course: snapshot.data!.$1),
                        ),
                      );
                      if (!mounted) return;
                      final next = _load();
                      setState(() {
                        _data = next;
                      });
                    },
                  ),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder(
          future: _data,
          builder: (context, snapshot) {
            final data = snapshot.data;
            if (data == null) return const Center(child: CircularProgressIndicator());
            final (course, progress) = data;
            int done(LetterUnit u) => course
                .stationsOf(u)
                .where((s) => progress[s.progressId(u)]?.completed ?? false)
                .length;
            final next = course.letters
                .where((u) => done(u) < course.stationsOf(u).length)
                .firstOrNull;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    Text(
                      l.letterJourneySubtitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    for (var i = 0; i < course.letters.length; i++)
                      Align(
                        // A winding path: left, middle, right, middle, …
                        alignment: Alignment([-0.7, 0.0, 0.7, 0.0][i % 4], 0),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _Island(
                            unit: course.letters[i],
                            done: done(course.letters[i]),
                            total: course.stationsOf(course.letters[i]).length,
                            isNext: course.letters[i] == next,
                            color: scheme.primary,
                            onTap: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      LetterUnitScreen(course: course, unit: course.letters[i]),
                                ),
                              );
                              if (mounted) {
                                setState(() {
                                  _data = _load();
                                });
                              }
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Island extends StatelessWidget {
  const _Island({
    required this.unit,
    required this.done,
    required this.total,
    required this.isNext,
    required this.color,
    required this.onTap,
  });

  final LetterUnit unit;
  final int done;
  final int total;
  final bool isNext;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final finished = done == total;
    final circle = Squishy(
      key: Key('letter_${unit.id}'),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: finished ? const Color(0xFFFFD54F) : Theme.of(context).colorScheme.surface,
              border: Border.all(color: isNext ? color : color.withValues(alpha: 0.25), width: 5),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.18),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(unit.anchor.emoji!, style: const TextStyle(fontSize: 34)),
                Text(unit.label, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(finished ? '⭐ $done/$total' : '$done/$total'),
        ],
      ),
    );
    return isNext ? Bobbing(child: circle) : circle;
  }
}

// ===========================================================================
// One letter island with its stations
// ===========================================================================

class LetterUnitScreen extends StatefulWidget {
  const LetterUnitScreen({super.key, required this.course, required this.unit, this.random});

  final LetterCourse course;
  final LetterUnit unit;
  final Random? random;

  @override
  State<LetterUnitScreen> createState() => _LetterUnitScreenState();
}

class _LetterUnitScreenState extends State<LetterUnitScreen> {
  Future<Map<String, ProgressEntry>>? _progress;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _progress ??= AppScope.servicesOf(context).progress.all(ProgressType.letterStation);
  }

  Future<void> _open(LetterStation s) async {
    final unit = widget.unit;
    final random = widget.random ?? Random();
    final screen = switch (s) {
      LetterStation.meet => MeetLetterScreen(unit: unit),
      LetterStation.listen => ListenDetectiveScreen(unit: unit, random: random),
      LetterStation.find => FindLetterScreen(unit: unit, random: random),
      LetterStation.trace => TraceLetterScreen(unit: unit),
      LetterStation.syllables => SyllableScreen(course: widget.course, unit: unit, random: random),
      LetterStation.read => ReadWordsScreen(course: widget.course, unit: unit, random: random),
      LetterStation.practice => PracticeScreen(course: widget.course, unit: unit),
    };
    final services = AppScope.servicesOf(context);
    final stars = await Navigator.of(context).push<int>(MaterialPageRoute(builder: (_) => screen));
    if (stars == null) return;
    await services.progress.recordCompletion(
      ProgressType.letterStation,
      s.progressId(unit),
      stars: stars,
    );
    if (!mounted) return;
    setState(() {
      _progress = services.progress.all(ProgressType.letterStation);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final unit = widget.unit;
    final scheme = Theme.of(context).colorScheme;
    final titles = {
      LetterStation.meet: l.letterStationMeet,
      LetterStation.listen: l.letterStationListen,
      LetterStation.find: l.letterStationFind,
      LetterStation.trace: l.letterStationTrace,
      LetterStation.syllables: l.letterStationSyllables,
      LetterStation.read: l.letterStationRead,
      LetterStation.practice: l.letterStationPractice,
    };
    final i = widget.course.letters.indexOf(unit);
    final next = i + 1 < widget.course.letters.length ? widget.course.letters[i + 1] : null;
    return Scaffold(
      appBar: AppBar(title: Text(unit.label)),
      body: SafeArea(
        child: FutureBuilder(
          future: _progress,
          builder: (context, snapshot) {
            final progress = snapshot.data ?? const {};
            ProgressEntry? entry(LetterStation s) => progress[s.progressId(unit)];
            final allDone = widget.course
                .stationsOf(unit)
                .every((s) => entry(s)?.completed ?? false);
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    Center(
                      child: Bobbing(
                        child: Text(unit.anchor.emoji!, style: const TextStyle(fontSize: 84)),
                      ),
                    ),
                    Center(child: _AnlautWord(unit.anchor.text, unit)),
                    const SizedBox(height: 16),
                    for (final s in widget.course.stationsOf(unit))
                      Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          key: Key('station_${s.name}'),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          leading: Text(s.emoji, style: const TextStyle(fontSize: 32)),
                          title: Text(
                            titles[s]!,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                          ),
                          trailing: entry(s)?.completed ?? false
                              ? Text('⭐' * entry(s)!.stars)
                              : Icon(
                                  Icons.play_circle_fill_rounded,
                                  color: scheme.primary,
                                  size: 34,
                                ),
                          onTap: () => _open(s),
                        ),
                      ),
                    Card(
                      color: const Color(0xFFEAF2FF),
                      child: ListTile(
                        key: const Key('unitLernstand'),
                        leading: const Text('📒', style: TextStyle(fontSize: 30)),
                        title: Text(
                          l.lernstandOpen,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                LernstandLetterScreen(course: widget.course, unit: unit),
                          ),
                        ),
                      ),
                    ),
                    if (allDone)
                      Confetti(
                        child: Card(
                          key: const Key('letterDone'),
                          color: const Color(0xFFFFF3C4),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              children: [
                                const Mascot(size: 90, mood: MascotMood.cheer),
                                Text(
                                  '🏆 ${l.letterDone}',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF5D4300),
                                  ),
                                ),
                                if (next != null)
                                  Text(
                                    l.letterNext(next.label),
                                    style: const TextStyle(color: Color(0xFF5D4300)),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Common frame of a station: progress bar on top, content, sound feedback.
class _StationScaffold extends StatelessWidget {
  const _StationScaffold({required this.title, required this.progress, required this.child});

  final String title;
  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 400),
                    tween: Tween(end: progress),
                    builder: (_, v, _) => LinearProgressIndicator(value: v, minHeight: 10),
                  ),
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    ),
  );
}

class _SpeakButton extends StatelessWidget {
  const _SpeakButton({required this.onPressed, this.size = 40});

  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    key: const Key('speak'),
    iconSize: size,
    tooltip: AppLocalizations.of(context).listen,
    icon: const Icon(Icons.volume_up_rounded),
    onPressed: onPressed,
  );
}

// ===========================================================================
// 1. Kennenlernen: anchor picture, facts about it, the letter, more words
// ===========================================================================

class MeetLetterScreen extends StatefulWidget {
  const MeetLetterScreen({super.key, required this.unit});

  final LetterUnit unit;

  @override
  State<MeetLetterScreen> createState() => _MeetLetterScreenState();
}

class _MeetLetterScreenState extends State<MeetLetterScreen> {
  int _page = 0;

  /// Anchor card, one card per fact, then the letter with more words.
  int get _count => 2 + widget.unit.facts.length;

  String _speech(AppLocalizations l, int page) {
    final u = widget.unit;
    if (page == 0) return l.letterSoundAs(u.spoken, u.anchor.text);
    if (page <= u.facts.length) return u.facts[page - 1];
    return [u.spoken, for (final w in u.moreWords) w.text].join(', ');
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _say(context, _speech(AppLocalizations.of(context), 0));
    });
  }

  void _next() {
    final l = AppLocalizations.of(context);
    if (_page == _count - 1) {
      AppScope.servicesOf(context).audio.playEffect(SoundEffect.reward);
      Navigator.pop(context, 3);
      return;
    }
    setState(() => _page++);
    _say(context, _speech(l, _page));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final u = widget.unit;
    final text = Theme.of(context).textTheme;
    final Widget card;
    if (_page == 0) {
      card = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Bobbing(child: Text(u.anchor.emoji!, style: const TextStyle(fontSize: 120))),
          _AnlautWord(u.anchor.text, u, size: 56),
          const SizedBox(height: 8),
          Text(l.letterSoundAs(u.spoken, u.anchor.text), style: text.titleLarge),
        ],
      );
    } else if (_page <= u.facts.length) {
      card = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(u.anchor.emoji!, style: const TextStyle(fontSize: 72)),
          const SizedBox(height: 16),
          Text(
            u.facts[_page - 1],
            key: Key('fact_${_page - 1}'),
            textAlign: TextAlign.center,
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w600, height: 1.4),
          ),
        ],
      );
    } else {
      card = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            u.label,
            key: const Key('bigLetter'),
            style: const TextStyle(fontSize: 110, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          Text(l.letterWordsWith(u.upper), style: text.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              for (final w in [u.anchor, ...u.moreWords])
                ActionChip(
                  avatar: Text(w.emoji ?? '🔤'),
                  label: _AnlautWord(w.text, u, size: 20),
                  onPressed: () => _say(context, w.text),
                ),
            ],
          ),
        ],
      );
    }
    return _StationScaffold(
      title: l.letterStationMeet,
      progress: (_page + 1) / _count,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: PopIn(
                key: ValueKey(_page),
                child: Center(child: card),
              ),
            ),
            Row(
              children: [
                _SpeakButton(onPressed: () => _say(context, _speech(l, _page))),
                const Spacer(),
                FilledButton.icon(
                  key: const Key('meetNext'),
                  icon: Icon(
                    _page == _count - 1 ? Icons.check_rounded : Icons.arrow_forward_rounded,
                  ),
                  label: Text(_page == _count - 1 ? l.done : l.next),
                  onPressed: _next,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared logic of the question stations: index, mistakes, feedback.
mixin _Rounds<T extends StatefulWidget> on State<T> {
  int index = 0;
  int mistakes = 0;
  bool solved = false;
  bool wrongNow = false;

  int get total;

  void answer(bool right) {
    final audio = AppScope.servicesOf(context).audio;
    if (right) {
      audio.playEffect(SoundEffect.correct);
      setState(() {
        solved = true;
        wrongNow = false;
      });
    } else {
      audio.playEffect(SoundEffect.tryAgain);
      setState(() {
        mistakes++;
        wrongNow = true;
      });
    }
  }

  /// Next round, or back with the stars after the last one.
  void nextRound(VoidCallback onShow) {
    if (index == total - 1) {
      AppScope.servicesOf(context).audio.playEffect(SoundEffect.reward);
      Navigator.pop(context, _stars(mistakes));
      return;
    }
    setState(() {
      index++;
      solved = false;
      wrongNow = false;
    });
    onShow();
  }

  Widget nextButton(VoidCallback onShow) => AnimatedOpacity(
    duration: const Duration(milliseconds: 200),
    opacity: solved ? 1 : 0,
    child: FilledButton.icon(
      key: const Key('roundNext'),
      icon: const Icon(Icons.arrow_forward_rounded),
      label: Text(AppLocalizations.of(context).next),
      onPressed: solved ? () => nextRound(onShow) : null,
    ),
  );
}

// ===========================================================================
// 2. Hör-Detektiv: start, middle or end?
// ===========================================================================

class ListenDetectiveScreen extends StatefulWidget {
  const ListenDetectiveScreen({super.key, required this.unit, required this.random});

  final LetterUnit unit;
  final Random random;

  @override
  State<ListenDetectiveScreen> createState() => _ListenDetectiveScreenState();
}

class _ListenDetectiveScreenState extends State<ListenDetectiveScreen>
    with _Rounds<ListenDetectiveScreen> {
  late final List<DetectiveWord> _words = [...widget.unit.detective]..shuffle(widget.random);

  @override
  int get total => _words.length;

  void _show() => _say(context, _words[index].word);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _show();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final w = _words[index];
    final labels = {
      SoundPosition.start: (l.letterPosStart, '■ □ □'),
      SoundPosition.middle: (l.letterPosMiddle, '□ ■ □'),
      SoundPosition.end: (l.letterPosEnd, '□ □ ■'),
    };
    return _StationScaffold(
      title: l.letterStationListen,
      progress: (index + (solved ? 1 : 0)) / total,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              l.letterListenTask(widget.unit.upper),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            Expanded(
              child: PopIn(
                key: ValueKey(index),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(w.emoji, style: const TextStyle(fontSize: 110)),
                    // The word is shown only after the answer: this is about
                    // listening, not reading.
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 300),
                      opacity: solved ? 1 : 0,
                      child: Text(
                        w.word,
                        style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _SpeakButton(onPressed: _show, size: 48),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                for (final p in SoundPosition.values)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: FilledButton.tonal(
                        key: Key('pos_${p.name}'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: solved && p == w.position
                              ? const Color(0xFFB9F6CA)
                              : null,
                        ),
                        onPressed: solved ? null : () => answer(p == w.position),
                        child: Column(
                          children: [
                            Text(labels[p]!.$2, style: const TextStyle(fontSize: 18)),
                            Text(labels[p]!.$1, maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            nextButton(_show),
          ],
        ),
      ),
    );
  }
}

// ===========================================================================
// 3. Buchstaben fangen: tap every U and u
// ===========================================================================

class FindLetterScreen extends StatefulWidget {
  const FindLetterScreen({super.key, required this.unit, required this.random});

  final LetterUnit unit;
  final Random random;

  @override
  State<FindLetterScreen> createState() => _FindLetterScreenState();
}

class _FindLetterScreenState extends State<FindLetterScreen> {
  late final List<String> _board = LetterBoard.build(widget.unit, widget.random);
  final _found = <int>{};
  int? _wrong;
  int _mistakes = 0;

  int get _targets => _board.where((s) => LetterBoard.isTarget(widget.unit, s)).length;

  void _tap(int i) {
    if (_found.contains(i)) return;
    final audio = AppScope.servicesOf(context).audio;
    if (LetterBoard.isTarget(widget.unit, _board[i])) {
      audio.playEffect(SoundEffect.correct);
      setState(() {
        _found.add(i);
        _wrong = null;
      });
      if (_found.length == _targets) {
        Future<void>.delayed(const Duration(milliseconds: 700), () {
          if (!mounted) return;
          audio.playEffect(SoundEffect.reward);
          Navigator.pop(context, _stars(_mistakes));
        });
      }
    } else {
      audio.playEffect(SoundEffect.tryAgain);
      setState(() {
        _mistakes++;
        _wrong = i;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final u = widget.unit;
    final task = u.upper == u.lower ? l.letterFindOne(u.upper) : l.letterFindTask(u.upper, u.lower);
    const colors = [
      Color(0xFFFFCDD2),
      Color(0xFFBBDEFB),
      Color(0xFFC8E6C9),
      Color(0xFFFFF9C4),
      Color(0xFFE1BEE7),
      Color(0xFFFFE0B2),
    ];
    return _StationScaffold(
      title: l.letterStationFind,
      progress: _found.length / _targets,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    task,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                _SpeakButton(onPressed: () => _say(context, task)),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.count(
                crossAxisCount: 4,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: [
                  for (var i = 0; i < _board.length; i++)
                    Bobbing(
                      height: 3.0 + i % 4,
                      child: Squishy(
                        key: Key('bubble_$i'),
                        onTap: () => _tap(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _found.contains(i)
                                ? const Color(0xFF69F0AE)
                                : _wrong == i
                                ? const Color(0xFFFF8A80)
                                : colors[i % colors.length],
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _found.contains(i) ? '✓' : _board[i],
                            style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF222222),
                            ),
                          ),
                        ),
                      ),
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

// ===========================================================================
// Nachspuren: trace the letter with a finger in writing direction
// ===========================================================================

class TraceLetterScreen extends StatefulWidget {
  const TraceLetterScreen({super.key, required this.unit});

  final LetterUnit unit;

  @override
  State<TraceLetterScreen> createState() => _TraceLetterScreenState();
}

class _TraceLetterScreenState extends State<TraceLetterScreen>
    with _Rounds<TraceLetterScreen>, SingleTickerProviderStateMixin {
  /// First the capital, then the small letter ("M", then "m").
  late final List<String> _rounds = {widget.unit.upper, widget.unit.lower}.toList();
  late Tracer _tracer = Tracer(TraceLayout.of(_rounds[0])!);
  final List<Offset> _trail = [];
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true, count: 40);
  bool _hint = false;

  @override
  int get total => _rounds.length;

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  String _task(AppLocalizations l) => l.traceTask(_rounds[index]);

  void _show() {
    setState(() {
      _tracer = Tracer(TraceLayout.of(_rounds[index])!);
      _trail.clear();
    });
    _say(context, _task(AppLocalizations.of(context)));
  }

  void _down(Offset units) {
    if (solved) return;
    final ok = _tracer.down(units);
    setState(() {
      _trail
        ..clear()
        ..add(units);
      _hint = !ok;
    });
    if (!ok) _pulse.forward(from: 0);
    _check();
  }

  void _move(Offset units) {
    if (solved || !_tracer.active) return;
    final slips = _tracer.slips;
    _tracer.move(units);
    if (_tracer.slips > slips) {
      AppScope.servicesOf(context).audio.playEffect(SoundEffect.tryAgain);
      mistakes++;
    }
    setState(() => _trail.add(units));
    _check();
  }

  void _up() {
    _tracer.up();
    setState(_trail.clear);
  }

  void _check() {
    if (_tracer.done && !solved) answer(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return _StationScaffold(
      title: l.letterStationTrace,
      progress: (index + _tracer.progress) / total,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _task(l),
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                _SpeakButton(onPressed: () => _say(context, _task(l))),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  final size = box.biggest;
                  final fit = TraceFit(size, _tracer.layout);
                  return Listener(
                    key: const Key('traceCanvas'),
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (e) => _down(fit.toUnits(e.localPosition)),
                    onPointerMove: (e) => _move(fit.toUnits(e.localPosition)),
                    onPointerUp: (_) => _up(),
                    onPointerCancel: (_) => _up(),
                    child: AnimatedBuilder(
                      animation: _pulse,
                      builder: (_, _) => CustomPaint(
                        size: size,
                        painter: _TracePainter(
                          tracer: _tracer,
                          fit: fit,
                          trail: List.of(_trail),
                          pulse: _pulse.value,
                          hint: _hint,
                          done: solved,
                          ink: scheme.primary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            nextButton(_show),
          ],
        ),
      ),
    );
  }
}

class _TracePainter extends CustomPainter {
  _TracePainter({
    required this.tracer,
    required this.fit,
    required this.trail,
    required this.pulse,
    required this.hint,
    required this.done,
    required this.ink,
  });

  final Tracer tracer;
  final TraceFit fit;
  final List<Offset> trail;
  final double pulse;
  final bool hint;
  final bool done;
  final Color ink;

  static const _go = Color(0xFF2EB872);

  @override
  void paint(Canvas canvas, Size size) {
    final s = fit.scale;
    // Vierliniensystem as in a first-grade notebook; the x-height band
    // between middle and base line is lightly tinted.
    double y(double u) => fit.toPx(Offset(0, u)).dy;
    canvas.drawRect(
      Rect.fromLTRB(0, y(0.5), size.width, y(1)),
      Paint()..color = const Color(0xFF8AB6F9).withValues(alpha: 0.10),
    );
    for (final (u, a) in [(0.0, 0.35), (0.5, 0.35), (1.0, 0.8), (1.4, 0.35)]) {
      canvas.drawLine(
        Offset(0, y(u)),
        Offset(size.width, y(u)),
        Paint()
          ..color = const Color(0xFF5B8DEF).withValues(alpha: a)
          ..strokeWidth = u == 1.0 ? 2.5 : 1.5,
      );
    }

    Path path(List<Offset> pts) {
      final p = Path()..moveTo(fit.toPx(pts.first).dx, fit.toPx(pts.first).dy);
      for (final q in pts.skip(1)) {
        final px = fit.toPx(q);
        p.lineTo(px.dx, px.dy);
      }
      return p;
    }

    Paint line(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // The letter to trace (grey), then what is already traced (colour).
    final strokes = tracer.layout.strokes;
    for (final st in strokes) {
      if (st.isDot) {
        canvas.drawCircle(
          fit.toPx(st.points.first),
          0.09 * s,
          Paint()..color = const Color(0xFFDADCE5),
        );
      } else {
        canvas.drawPath(path(st.points), line(const Color(0xFFDADCE5), 0.19));
      }
    }
    final color = done ? _go : ink;
    for (var i = 0; i < strokes.length; i++) {
      final st = strokes[i];
      final List<Offset> pts;
      if (i < tracer.stroke) {
        pts = st.points;
      } else if (i == tracer.stroke && tracer.point > 0) {
        pts = st.points.sublist(0, tracer.point + 1);
      } else {
        continue;
      }
      if (st.isDot) {
        canvas.drawCircle(fit.toPx(pts.first), 0.08 * s, Paint()..color = color);
      } else {
        canvas.drawPath(path(pts), line(color, 0.12));
      }
    }

    // The finger's own line.
    if (trail.length > 1) {
      canvas.drawPath(path(trail), line(const Color(0xFFFF9F43).withValues(alpha: 0.7), 0.05));
    }

    // Green dot where to go on, with an arrow showing the direction.
    final next = tracer.next;
    if (next != null && !done) {
      final at = fit.toPx(next);
      final r = (hint ? 0.13 : 0.085) * s * (1 + 0.15 * pulse);
      canvas.drawCircle(at, r, Paint()..color = _go);
      canvas.drawCircle(at, r * 0.4, Paint()..color = Colors.white);
      final ahead = tracer.ahead;
      if (ahead != null && !tracer.active) {
        final to = fit.toPx(ahead);
        final d = to - at;
        if (d.distance > 1) {
          final dir = d / d.distance;
          final from = at + dir * (r + 4);
          final tip = from + dir * 0.22 * s;
          final side = Offset(-dir.dy, dir.dx) * 0.06 * s;
          final arrow = Paint()
            ..color = _go
            ..strokeWidth = 0.035 * s
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke;
          canvas.drawLine(from, tip, arrow);
          canvas.drawLine(tip, tip - dir * 0.07 * s + side, arrow);
          canvas.drawLine(tip, tip - dir * 0.07 * s - side, arrow);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_TracePainter old) => true;
}

// ===========================================================================
// 4. Silben-Schaukel: join sounds to syllables, then pick the heard one
// ===========================================================================

class SyllableScreen extends StatefulWidget {
  const SyllableScreen({super.key, required this.course, required this.unit, required this.random});

  final LetterCourse course;
  final LetterUnit unit;
  final Random random;

  @override
  State<SyllableScreen> createState() => _SyllableScreenState();
}

class _SyllableScreenState extends State<SyllableScreen> with _Rounds<SyllableScreen> {
  late final List<String> _join = widget.unit.syllables;

  /// Listening questions: each syllable of this unit once, with choices
  /// from all syllables learned so far.
  late final List<(String, List<String>)> _questions = () {
    final i = widget.course.letters.indexOf(widget.unit);
    final pool = {for (final u in widget.course.letters.take(i + 1)) ...u.syllables}.toList();
    return [
      for (final s in [..._join]..shuffle(widget.random))
        (
          s,
          ([s, ...(pool.where((p) => p != s).toList()..shuffle(widget.random)).take(2)]
            ..shuffle(widget.random)),
        ),
    ];
  }();

  bool _joined = false;

  @override
  int get total => _join.length + _questions.length;

  bool get _inJoin => index < _join.length;

  void _show() {
    _joined = false;
    if (!_inJoin) _say(context, _questions[index - _join.length].$1);
  }

  /// "M" + "a" for "Ma"; "a" + "m" for "am".
  (String, String) _split(String s) {
    final first = widget.course.letters
        .map((u) => u.lower)
        .where((g) => s.toLowerCase().startsWith(g) && g.length < s.length)
        .fold<String>(s.substring(0, 1), (a, b) => b.length > a.length ? b : a);
    final n = first.length;
    return (s.substring(0, n), s.substring(n));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final Widget body;
    if (_inJoin) {
      final s = _join[index];
      final (a, b) = _split(s);
      Widget tile(String t, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c, width: 3),
        ),
        child: Text(
          t,
          style: TextStyle(fontSize: 64, fontWeight: FontWeight.w900, color: c),
        ),
      );
      body = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              tile(a, _syllableColors[0]),
              AnimatedContainer(
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeInOut,
                width: _joined ? 0 : 90,
              ),
              tile(b, _syllableColors[0]),
            ],
          ),
          const SizedBox(height: 24),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 300),
            opacity: _joined ? 1 : 0,
            child: Text(
              s,
              key: const Key('syllableResult'),
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: 24),
          if (!_joined)
            FilledButton.icon(
              key: const Key('syllableJoin'),
              icon: const Icon(Icons.join_inner_rounded),
              label: Text(l.syllableJoin),
              onPressed: () {
                setState(() => _joined = true);
                // Stretch the sounds first, then say the syllable.
                _say(context, s);
                answer(true);
              },
            )
          else
            _SpeakButton(onPressed: () => _say(context, s)),
        ],
      );
    } else {
      final (right, options) = _questions[index - _join.length];
      body = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            l.syllableWhich,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          _SpeakButton(onPressed: () => _say(context, right), size: 56),
          const SizedBox(height: 24),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            alignment: WrapAlignment.center,
            children: [
              for (final o in options)
                Squishy(
                  key: Key('syllableOption_$o'),
                  onTap: solved ? null : () => answer(o == right),
                  child: Container(
                    width: 120,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: solved && o == right
                          ? const Color(0xFFB9F6CA)
                          : Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _syllableColors[0], width: 3),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      o,
                      style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
    }
    return _StationScaffold(
      title: l.letterStationSyllables,
      progress: (index + (solved ? 1 : 0)) / total,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: PopIn(key: ValueKey(index), child: body),
            ),
            nextButton(_show),
          ],
        ),
      ),
    );
  }
}

// ===========================================================================
// 5. Lesen & Hören: read a word, pick the picture or check by listening
// ===========================================================================

class ReadWordsScreen extends StatefulWidget {
  const ReadWordsScreen({
    super.key,
    required this.course,
    required this.unit,
    required this.random,
  });

  final LetterCourse course;
  final LetterUnit unit;
  final Random random;

  @override
  State<ReadWordsScreen> createState() => _ReadWordsScreenState();
}

class _ReadWordsScreenState extends State<ReadWordsScreen> with _Rounds<ReadWordsScreen> {
  late final List<LetterWord> _words = widget.course.readWords(widget.unit)..shuffle(widget.random);

  /// Pictures for wrong choices: every picture of the course.
  late final List<String> _pictures = {
    for (final u in widget.course.letters) ...[
      for (final w in [u.anchor, ...u.moreWords, ...u.words])
        if (w.emoji != null) w.emoji!,
    ],
    for (final w in widget.course.wordBank)
      if (w.emoji != null) w.emoji!,
  }.toList();

  late List<String> _options = _optionsFor(0);
  bool _listened = false;

  List<String> _optionsFor(int i) {
    final right = _words[i].emoji;
    if (right == null) return const [];
    final wrong = _pictures.where((p) => p != right).toList()..shuffle(widget.random);
    return [right, ...wrong.take(2)]..shuffle(widget.random);
  }

  @override
  int get total => _words.length;

  void _show() {
    _options = _optionsFor(index);
    _listened = false;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final w = _words[index];
    final text = Theme.of(context).textTheme;
    final hasPicture = w.emoji != null;
    return _StationScaffold(
      title: l.letterStationRead,
      progress: (index + (solved ? 1 : 0)) / total,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              hasPicture ? l.readPickPicture : l.readAloudTask,
              textAlign: TextAlign.center,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            Expanded(
              child: PopIn(
                key: ValueKey(index),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SyllableWord(w, key: const Key('readWord'), size: w.text.length > 8 ? 44 : 64),
                    const SizedBox(height: 24),
                    if (hasPicture)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (final p in _options)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Squishy(
                                key: Key('pic_$p'),
                                onTap: solved
                                    ? null
                                    : () {
                                        answer(p == w.emoji);
                                        if (p == w.emoji) _say(context, w.text);
                                      },
                                child: Container(
                                  width: 92,
                                  height: 92,
                                  decoration: BoxDecoration(
                                    color: solved && p == w.emoji
                                        ? const Color(0xFFB9F6CA)
                                        : Theme.of(context).colorScheme.surface,
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(p, style: const TextStyle(fontSize: 56)),
                                ),
                              ),
                            ),
                        ],
                      )
                    else ...[
                      // Names and words without a picture: read aloud first,
                      // then listen and check yourself.
                      FilledButton.tonalIcon(
                        key: const Key('readListen'),
                        icon: const Icon(Icons.volume_up_rounded),
                        label: Text(l.listen),
                        onPressed: () {
                          _say(context, w.text);
                          setState(() => _listened = true);
                        },
                      ),
                      const SizedBox(height: 16),
                      if (_listened && !solved)
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          alignment: WrapAlignment.center,
                          children: [
                            FilledButton.icon(
                              key: const Key('readRight'),
                              icon: const Text('👍'),
                              label: Text(l.readRight),
                              onPressed: () => answer(true),
                            ),
                            OutlinedButton.icon(
                              key: const Key('readAgain'),
                              icon: const Text('🤔'),
                              label: Text(l.readAgain),
                              onPressed: () {
                                answer(false);
                                setState(() => _listened = false);
                              },
                            ),
                          ],
                        ),
                    ],
                  ],
                ),
              ),
            ),
            nextButton(_show),
          ],
        ),
      ),
    );
  }
}

// ===========================================================================
// 6. Lesen üben: Silbenteppich and every readable word – also for home
// ===========================================================================

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key, required this.course, required this.unit});

  final LetterCourse course;
  final LetterUnit unit;

  /// The reading list as text for parents (with syllable dashes).
  static String shareText(LetterCourse course, LetterUnit unit, AppLocalizations l) {
    final words = course.practiceWords(unit);
    String line(List<LetterWord> list) => list.map((w) => w.syllableText).join('   ');
    return [
      '📚 ${l.letterStationPractice}: ${unit.label}',
      if (course.syllableCarpet(unit).isNotEmpty) ...[
        '',
        '${l.practiceCarpet}:',
        course.syllableCarpet(unit).join('   '),
      ],
      if (words.fresh.isNotEmpty) ...['', '${l.practiceNew(unit.upper)}:', line(words.fresh)],
      if (words.repeat.isNotEmpty) ...['', '${l.practiceRepeat}:', line(words.repeat)],
    ].join('\n');
  }

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final _read = <String>{};

  void _tap(String text) {
    _say(context, text);
    setState(() => _read.add(text));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final u = widget.unit;
    final course = widget.course;
    final carpet = course.syllableCarpet(u);
    final words = course.practiceWords(u);
    final total = carpet.length + words.fresh.length + words.repeat.length;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    Widget heading(String t) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(t, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
    );

    Widget wordCard(LetterWord w) {
      final done = _read.contains(w.text);
      return Squishy(
        key: Key('practice_${w.text}'),
        onTap: () => _tap(w.text),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: done ? const Color(0xFFE6F9EC) : scheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: done ? const Color(0xFF34C759) : scheme.outlineVariant),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (w.emoji != null) ...[
                Text(w.emoji!, style: const TextStyle(fontSize: 26)),
                const SizedBox(width: 8),
              ],
              Flexible(child: SyllableWord(w, size: 28)),
            ],
          ),
        ),
      );
    }

    return _StationScaffold(
      title: l.letterStationPractice,
      progress: total == 0 ? 1 : _read.length / total,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(l.practiceHint, style: text.bodyLarge),
          if (carpet.isNotEmpty) ...[
            heading('🟦🟥 ${l.practiceCarpet}'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final c in carpet)
                  Squishy(
                    key: Key('carpet_$c'),
                    onTap: () => _tap(c),
                    child: Container(
                      width: 76,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _read.contains(c)
                            ? const Color(0xFFE6F9EC)
                            : _syllableColors[0].withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        c,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: _syllableColors[0],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (words.fresh.isNotEmpty) ...[
            heading('⭐ ${l.practiceNew(u.upper)} (${words.fresh.length})'),
            Wrap(spacing: 10, runSpacing: 10, children: [for (final w in words.fresh) wordCard(w)]),
          ],
          if (words.repeat.isNotEmpty) ...[
            heading('🔁 ${l.practiceRepeat} (${words.repeat.length})'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [for (final w in words.repeat) wordCard(w)],
            ),
          ],
          const SizedBox(height: 24),
          Builder(
            builder: (context) => OutlinedButton.icon(
              key: const Key('practiceShare'),
              icon: const Icon(Icons.share_rounded),
              label: Text(l.practiceShare),
              onPressed: () => shareOrCopy(
                context,
                PracticeScreen.shareText(course, u, l),
                subject: '${l.letterStationPractice}: ${u.label}',
              ),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            key: const Key('practiceDone'),
            icon: const Icon(Icons.check_rounded),
            label: Text(l.practiceDone),
            onPressed: () {
              AppScope.servicesOf(context).audio.playEffect(SoundEffect.reward);
              Navigator.pop(context, 3);
            },
          ),
        ],
      ),
    );
  }
}
