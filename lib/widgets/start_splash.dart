import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'mascot.dart';

/// Animated start screen of the iOS / Android app (the web version has the
/// same animation in web/index.html): the Lern-Panda pops in and waves, the
/// letters of "Lernzeit" drop in one by one, letter bubbles rise and a bar
/// with a star fills up. Runs once ([duration]), so the screen settles.
class StartSplash extends StatefulWidget {
  const StartSplash({super.key, this.duration = const Duration(milliseconds: 2600)});

  final Duration duration;

  static const background = Color(0xFFFFF8EC);
  static const letterColors = [
    Color(0xFF4F8EF7),
    Color(0xFFF7B32B),
    Color(0xFF2EC4B6),
    Color(0xFFB57EDC),
    Color(0xFFFF7A50),
    Color(0xFF3FA796),
    Color(0xFFE5484D),
    Color(0xFF5B5BD6),
  ];

  @override
  State<StartSplash> createState() => _StartSplashState();
}

class _StartSplashState extends State<StartSplash> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration)
    ..forward();

  static const _bubbles = ['A', 'b', '3', '⭐', 'M', '7', '✏️', 'O', '+', '📖', 'u', '5'];
  static const _lefts = [.03, .84, .10, .78, .02, .88, .12, .80, .05, .90, .08, .82];

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// 0..1 progress of the part of the animation between [from] and [to].
  double _part(double from, double to, [Curve curve = Curves.linear]) =>
      curve.transform(((_c.value - from) / (to - from)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return ColoredBox(
      color: StartSplash.background,
      child: LayoutBuilder(
        builder: (context, box) {
          final side = box.biggest.shortestSide;
          final panda = (side * 0.36).clamp(140.0, 240.0);
          final font = (side * 0.11).clamp(44.0, 72.0);
          return AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = reduce ? 1.0 : _c.value;
              return Stack(
                children: [
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment(0, -1),
                          radius: 1.3,
                          colors: [Color(0xFFE4F0FF), StartSplash.background, Color(0xFFFFF1DC)],
                          stops: [0, .55, 1],
                        ),
                      ),
                    ),
                  ),
                  if (!reduce)
                    for (final (i, b) in _bubbles.indexed) _bubble(box.biggest, i, b, t),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Transform.translate(
                          offset: Offset(0, 40 * (1 - _part(0, .3, Curves.easeOutBack))),
                          child: Transform.scale(
                            scale: reduce ? 1 : .3 + .7 * _part(0, .3, Curves.easeOutBack),
                            child: Opacity(
                              opacity: reduce ? 1 : _part(0, .15),
                              child: Mascot(key: const Key('splashPanda'), size: panda),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final (i, ch) in 'Lernzeit'.split('').indexed)
                              _letter(ch, i, font, reduce),
                          ],
                        ),
                        const SizedBox(height: 18),
                        _bar(
                          (side * 0.5).clamp(220.0, 320.0),
                          reduce ? .6 : _part(.1, 1, Curves.easeOut),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _letter(String ch, int i, double font, bool reduce) {
    final start = .2 + i * .03;
    final p = reduce ? 1.0 : _part(start, start + .22, Curves.easeOutBack);
    return Opacity(
      opacity: p.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, -60 * (1 - p)),
        child: Transform.rotate(
          angle: -.2 * (1 - p),
          child: Text(
            ch,
            style: TextStyle(
              fontSize: font,
              fontWeight: FontWeight.w900,
              color: StartSplash.letterColors[i],
              height: 1,
              shadows: const [Shadow(offset: Offset(0, 3), color: Color(0x14000000))],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bar(double width, double p) {
    final fill = .08 + .92 * p;
    return SizedBox(
      width: width,
      height: 28,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.centerLeft,
        children: [
          Container(
            height: 16,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
          ),
          Container(
            height: 16,
            width: width * fill,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF8EE4AF), Color(0xFF5CCB8C)]),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Positioned(
            left: width * fill - 14,
            child: Transform.rotate(
              angle: p * 4 * pi,
              child: const Text('⭐', style: TextStyle(fontSize: 24)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubble(Size size, int i, String text, double t) {
    // Each bubble starts at a different point of its rise.
    final phase = (t * 0.6 + i / _bubbles.length) % 1.0;
    final emoji = !RegExp(r'^[A-Za-z0-9+]$').hasMatch(text);
    final opacity = phase < .1 ? phase * 10 : (phase > .9 ? (1 - phase) * 10 : 1.0);
    return Positioned(
      left: size.width * _lefts[i] + sin(phase * pi * 2) * 14,
      top: size.height * (1.05 - phase * 1.15),
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0) * .95,
        child: Container(
          width: 50,
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: emoji ? Colors.white : StartSplash.letterColors[i % 6],
            boxShadow: const [
              BoxShadow(color: Color(0x1F28285A), blurRadius: 12, offset: Offset(0, 5)),
            ],
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: emoji ? 24 : 24,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
