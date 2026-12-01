import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_scope.dart';
import '../../core/theme.dart';
import '../../data/progress_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/story.dart';
import '../../services/audio_service.dart';
import '../../services/story_player.dart';
import '../../widgets/new_badges_dialog.dart';
import 'story_library_screen.dart';

/// Plays a story: play/pause, ±10 seconds, speed 0.75×/1×/1.25× and
/// read-along text that highlights the current sentence. Tapping a sentence
/// jumps there.
class StoryPlayerScreen extends StatefulWidget {
  const StoryPlayerScreen({
    super.key,
    required this.story,
    this.autoplay = true,
    this.progressType = ProgressType.story,
    this.progressId,
  });

  final Story story;

  /// Start reading right away (stories). Reading texts wait for the child.
  final bool autoplay;

  /// What finishing counts as: a story (default) or e.g. a Lernmaterial.
  final ProgressType progressType;

  /// Progress item id; defaults to the story id.
  final String? progressId;

  @override
  State<StoryPlayerScreen> createState() => _StoryPlayerScreenState();
}

class _StoryPlayerScreenState extends State<StoryPlayerScreen> {
  StoryEngine? _engine;
  bool _showText = true;
  bool _finishedHandled = false;
  int _lastScrolledParagraph = -1;

  /// Paragraphs as lists of segment indexes.
  late final List<List<int>> _paragraphs = _splitParagraphs(widget.story);
  late final List<GlobalKey> _paragraphKeys = [for (final _ in _paragraphs) GlobalKey()];
  late final List<TapGestureRecognizer> _taps = [
    for (var i = 0; i < widget.story.segments.length; i++)
      TapGestureRecognizer()..onTap = () => _engine?.seekToSegment(i),
  ];

  static List<List<int>> _splitParagraphs(Story story) {
    final result = <List<int>>[];
    for (var i = 0; i < story.segments.length; i++) {
      if (i == 0 || story.segments[i].newParagraph) result.add([]);
      result.last.add(i);
    }
    return result;
  }

  @override
  void initState() {
    super.initState();
    // Localizations and services are read after the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    final services = AppScope.servicesOf(context);
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await services.storyEngines.create(widget.story);
    if (!mounted) {
      result.engine.dispose();
      return;
    }
    setState(() => _engine = result.engine..addListener(_onEngineChanged));
    if (result.fellBackToVoice) {
      messenger.showSnackBar(SnackBar(content: Text(l.storyVoiceFallback)));
    }
    if (widget.autoplay) await result.engine.play();
  }

  void _onEngineChanged() {
    final engine = _engine!;
    if (engine.completed && !_finishedHandled) {
      _finishedHandled = true;
      final services = AppScope.servicesOf(context);
      services.audio.playEffect(SoundEffect.reward);
      services.progress
          .recordCompletion(
            widget.progressType,
            widget.progressId ?? widget.story.id,
            // Only stories earn a star; reading texts just count as done.
            stars: widget.progressType == ProgressType.story ? 1 : 0,
          )
          .then((_) {
            if (mounted) checkAndCelebrateBadges(context);
          });
    } else if (!engine.completed) {
      _finishedHandled = false;
    }
    _scrollToCurrent(engine.segmentIndex);
    setState(() {});
  }

  void _scrollToCurrent(int segment) {
    if (!_showText) return;
    final paragraph = _paragraphs.indexWhere((p) => p.contains(segment));
    if (paragraph < 0 || paragraph == _lastScrolledParagraph) return;
    _lastScrolledParagraph = paragraph;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _paragraphKeys[paragraph].currentContext;
      if (ctx != null && ctx.mounted) {
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.2,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _engine?.removeListener(_onEngineChanged);
    _engine?.dispose();
    for (final t in _taps) {
      t.dispose();
    }
    super.dispose();
  }

  String _time(Duration d) {
    final m = d.inMinutes;
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final engine = _engine;
    final story = widget.story;
    return Scaffold(
      appBar: AppBar(
        title: Text(story.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            key: const Key('toggleText'),
            tooltip: _showText ? l.playerHideText : l.playerShowText,
            icon: Icon(_showText ? Icons.subtitles_off_rounded : Icons.subtitles_rounded),
            onPressed: () => setState(() {
              _showText = !_showText;
              _lastScrolledParagraph = -1;
            }),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                Expanded(
                  child: _showText
                      ? _ReadAlongText(
                          story: story,
                          paragraphs: _paragraphs,
                          paragraphKeys: _paragraphKeys,
                          taps: _taps,
                          current: engine?.segmentIndex ?? 0,
                        )
                      : Center(child: StoryCover(story: story, size: 200)),
                ),
                if (engine != null && engine.completed)
                  _FinishedBanner(
                    onAgain: engine.play,
                    isStory: widget.progressType == ProgressType.story,
                  ),
                _Controls(engine: engine, timeLabel: _time),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReadAlongText extends StatelessWidget {
  const _ReadAlongText({
    required this.story,
    required this.paragraphs,
    required this.paragraphKeys,
    required this.taps,
    required this.current,
  });

  final Story story;
  final List<List<int>> paragraphs;
  final List<GlobalKey> paragraphKeys;
  final List<TapGestureRecognizer> taps;
  final int current;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = Theme.of(context).textTheme.titleLarge!.copyWith(height: 1.6, fontSize: 22);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Center(child: StoryCover(story: story, size: 96)),
        const SizedBox(height: 16),
        for (var p = 0; p < paragraphs.length; p++)
          Padding(
            key: paragraphKeys[p],
            padding: const EdgeInsets.only(bottom: 16),
            child: Text.rich(
              TextSpan(
                children: [
                  for (final i in paragraphs[p]) ...[
                    TextSpan(
                      text: story.segments[i].text,
                      recognizer: taps[i],
                      style: i == current
                          ? TextStyle(
                              backgroundColor: scheme.primaryContainer,
                              color: scheme.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            )
                          : null,
                    ),
                    const TextSpan(text: ' '),
                  ],
                ],
              ),
              style: base,
            ),
          ),
      ],
    );
  }
}

class _FinishedBanner extends StatelessWidget {
  const _FinishedBanner({required this.onAgain, required this.isStory});

  final VoidCallback onAgain;
  final bool isStory;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: const Key('storyFinished'),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded, color: LernzeitTheme.star, size: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isStory ? l.storyFinishedTitle : l.readingFinishedTitle,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(isStory ? l.storyFinishedText : l.readingFinishedText),
              ],
            ),
          ),
          TextButton(onPressed: onAgain, child: Text(l.storyListenAgain)),
        ],
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.engine, required this.timeLabel});

  final StoryEngine? engine;
  final String Function(Duration) timeLabel;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final e = engine;
    final total = e?.duration.inMilliseconds ?? 0;
    final progress = total == 0 ? 0.0 : (e!.position.inMilliseconds / total).clamp(0.0, 1.0);
    final approx = (e?.isEstimated ?? false) ? '~' : '';
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(value: progress, minHeight: 8),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(timeLabel(e?.position ?? Duration.zero)),
              const Spacer(),
              Text('$approx${timeLabel(e?.duration ?? Duration.zero)}'),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                key: const Key('back10'),
                tooltip: l.playerBack10,
                iconSize: 32,
                onPressed: e == null ? null : () => e.seekBy(const Duration(seconds: -10)),
                icon: const Icon(Icons.replay_10_rounded),
              ),
              const SizedBox(width: 20),
              SizedBox(
                width: 76,
                height: 76,
                child: IconButton.filled(
                  key: const Key('playPause'),
                  tooltip: (e?.playing ?? false) ? l.playerPause : l.playerPlay,
                  iconSize: 44,
                  onPressed: e?.togglePlay,
                  icon: Icon(
                    (e?.playing ?? false) ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              IconButton.filledTonal(
                key: const Key('forward10'),
                tooltip: l.playerForward10,
                iconSize: 32,
                onPressed: e == null ? null : () => e.seekBy(const Duration(seconds: 10)),
                icon: const Icon(Icons.forward_10_rounded),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Semantics(
            label: l.playerSpeed,
            child: SegmentedButton<double>(
              showSelectedIcon: false,
              segments: [
                for (final s in storySpeeds)
                  ButtonSegment(value: s, label: Text('${s.toString().replaceAll('.0', '')}×')),
              ],
              selected: {e?.speed ?? 1.0},
              onSelectionChanged: e == null ? null : (v) => e.setSpeed(v.first),
            ),
          ),
        ],
      ),
    );
  }
}
