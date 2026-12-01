import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/app_scope.dart';
import '../l10n/app_localizations.dart';
import '../models/subject.dart';

/// Short animated intro shown when the app starts, in the chosen language:
/// a bouncing book, the letters of "Lernzeit" popping in one by one in the
/// subject colours, then a greeting. Tap anywhere to skip.
///
/// Driven by a single [AnimationController] (no timers), and much shorter
/// when the device asks for reduced motion.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  static const duration = Duration(milliseconds: 2600);

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: IntroScreen.duration)..addStatusListener((status) {
        if (status == AnimationStatus.completed) _finish();
      });

  bool _done = false;
  bool _started = false;

  static const _word = 'Lernzeit';
  static final _letterColors = [
    for (final s in Subject.values) s.color,
    const Color(0xFFFF7A50),
    const Color(0xFF3FA796),
    const Color(0xFFE5484D),
    const Color(0xFF5B5BD6),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Respect "reduce motion": show the final frame briefly.
    if (MediaQuery.of(context).disableAnimations) {
      _controller.duration = const Duration(milliseconds: 600);
      _controller.value = 0.8;
    }
    _controller.forward();
  }

  void _finish() {
    if (_done) return;
    _done = true;
    widget.onDone();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Progress of a sub-animation between [start] and [end] (0–1 of the whole).
  double _interval(double start, double end, Curve curve) =>
      curve.transform(((_controller.value - start) / (end - start)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final profile = AppScope.of(context).profile;
    final scheme = Theme.of(context).colorScheme;
    final greeting = profile == null ? l.welcomeTitle : l.introWelcomeBack(profile.name);

    return Semantics(
      label: '${l.appTitle}. $greeting',
      button: true,
      onTapHint: l.introSkip,
      child: GestureDetector(
        key: const Key('introScreen'),
        behavior: HitTestBehavior.opaque,
        onTap: _finish,
        child: Scaffold(
          body: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final book = _interval(0.0, 0.3, Curves.elasticOut);
              final fadeOut = 1 - _interval(0.88, 1.0, Curves.easeIn);
              final greet = _interval(0.55, 0.75, Curves.easeOut);
              return Opacity(
                opacity: fadeOut,
                child: Stack(
                  children: [
                    // Floating sparkles in the background.
                    for (var i = 0; i < 7; i++) _sparkle(i),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Transform.scale(
                              scale: book,
                              child: Transform.rotate(
                                angle: (1 - book) * -0.6,
                                child: const Text('📚', style: TextStyle(fontSize: 96)),
                              ),
                            ),
                            const SizedBox(height: 12),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [for (var i = 0; i < _word.length; i++) _letter(i)],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Opacity(
                              opacity: greet,
                              child: Transform.translate(
                                offset: Offset(0, 20 * (1 - greet)),
                                child: Column(
                                  children: [
                                    Text(
                                      greeting,
                                      key: const Key('introGreeting'),
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context).textTheme.headlineSmall
                                          ?.copyWith(fontWeight: FontWeight.w800),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      l.introTagline,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context).textTheme.titleMedium
                                          ?.copyWith(color: scheme.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// One letter of "Lernzeit" dropping in with a bounce.
  Widget _letter(int i) {
    final start = 0.18 + i * 0.04;
    final t = _interval(start, start + 0.18, Curves.elasticOut);
    return Opacity(
      opacity: t.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, -40 * (1 - t)),
        child: Transform.scale(
          scale: 0.5 + 0.5 * t,
          child: Text(
            _word[i],
            style: TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.w900,
              color: _letterColors[i % _letterColors.length],
              shadows: const [Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 3))],
            ),
          ),
        ),
      ),
    );
  }

  /// A star that rises and twinkles; position is fixed per index.
  Widget _sparkle(int i) {
    final rnd = math.Random(i * 7 + 3);
    final x = rnd.nextDouble();
    final delay = rnd.nextDouble() * 0.4;
    final t = _interval(delay, delay + 0.6, Curves.easeOut);
    return Positioned.fill(
      child: Align(
        alignment: Alignment(x * 2 - 1, 0.9 - 1.6 * t),
        child: Opacity(
          opacity: math.sin(t * math.pi).clamp(0.0, 1.0),
          child: Text(i.isEven ? '✨' : '⭐', style: TextStyle(fontSize: 20.0 + rnd.nextInt(16))),
        ),
      ),
    );
  }
}
