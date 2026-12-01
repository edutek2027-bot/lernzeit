import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../core/app_scope.dart';
import '../../l10n/app_localizations.dart';
import '../../models/curriculum.dart';

/// Creates the video controller; replaceable in tests.
typedef VideoControllerFactory = VideoPlayerController Function(Uri url);

VideoPlayerController _networkController(Uri url) => VideoPlayerController.networkUrl(url);

/// Plays an optional Short. If the video cannot be loaded (offline, server
/// down, unsupported device) a friendly message is shown instead; nothing
/// else in the week depends on it.
class ShortPlayerScreen extends StatefulWidget {
  const ShortPlayerScreen({
    super.key,
    required this.short,
    this.controllerFactory = _networkController,
    this.loadTimeout = const Duration(seconds: 20),
  });

  final ShortVideo short;
  final VideoControllerFactory controllerFactory;
  final Duration loadTimeout;

  @override
  State<ShortPlayerScreen> createState() => _ShortPlayerScreenState();
}

class _ShortPlayerScreenState extends State<ShortPlayerScreen> {
  VideoPlayerController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    VideoPlayerController? controller;
    try {
      controller = widget.controllerFactory(Uri.parse(widget.short.url));
      await controller.initialize().timeout(widget.loadTimeout);
      if (!mounted) {
        await controller.dispose();
        return;
      }
      controller.addListener(_onVideo);
      setState(() => _controller = controller);
      await controller.play();
    } catch (e) {
      debugPrint('Short unavailable: $e');
      // Show the message right away; cleaning up must not block it.
      if (mounted) setState(() => _failed = true);
      unawaited(controller?.dispose().catchError((Object _) {}));
    }
  }

  void _onVideo() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller?.removeListener(_onVideo);
    _controller?.dispose();
    super.dispose();
  }

  void _togglePlay() {
    final c = _controller;
    if (c == null) return;
    final ended = c.value.position >= c.value.duration && c.value.duration > Duration.zero;
    if (ended) {
      c.seekTo(Duration.zero);
      c.play();
    } else if (c.value.isPlaying) {
      c.pause();
    } else {
      c.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = AppScope.of(context).curriculumLanguage;
    final c = _controller;
    final value = c?.value;
    final ended =
        value != null && value.duration > Duration.zero && value.position >= value.duration;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.short.title.resolve(lang)),
      ),
      body: SafeArea(
        child: Center(
          child: _failed
              ? Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(widget.short.posterEmoji, style: const TextStyle(fontSize: 72)),
                      const SizedBox(height: 16),
                      Text(
                        l.shortUnavailable,
                        key: const Key('shortUnavailable'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    ],
                  ),
                )
              : c == null
              ? const CircularProgressIndicator(color: Colors.white)
              : GestureDetector(
                  key: const Key('shortVideo'),
                  onTap: _togglePlay,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AspectRatio(aspectRatio: value!.aspectRatio, child: VideoPlayer(c)),
                      if (!value.isPlaying)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: const BoxDecoration(
                            color: Colors.black45,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            ended ? Icons.replay_rounded : Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 56,
                            semanticLabel: ended ? l.shortReplay : l.playerPlay,
                          ),
                        ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: VideoProgressIndicator(c, allowScrubbing: true),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
