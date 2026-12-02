import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// A gently floating child (e.g. a big emoji) to catch children's attention
/// without being busy.
class Bobbing extends StatefulWidget {
  const Bobbing({super.key, required this.child, this.height = 6});

  final Widget child;
  final double height;

  @override
  State<Bobbing> createState() => _BobbingState();
}

class _BobbingState extends State<Bobbing> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true, count: 6);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, child) => Transform.translate(
      offset: Offset(0, -widget.height * Curves.easeInOut.transform(_c.value)),
      child: child,
    ),
    child: widget.child,
  );
}

/// Slides and fades its child in after [delay] (for staggered entrances).
class PopIn extends StatelessWidget {
  const PopIn({super.key, required this.child, this.delay = Duration.zero});

  final Widget child;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final total = const Duration(milliseconds: 450) + delay;
    final start = delay.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      builder: (context, t, child) {
        final v = Curves.easeOutBack.transform(((t - start) / (1 - start)).clamp(0, 1));
        return Opacity(
          opacity: v.clamp(0, 1),
          child: Transform.translate(offset: Offset(0, 24 * (1 - v)), child: child),
        );
      },
      child: child,
    );
  }
}

/// Shrinks a little while pressed – makes big buttons feel alive.
class Squishy extends StatefulWidget {
  const Squishy({super.key, required this.child, required this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  State<Squishy> createState() => _SquishyState();
}

class _SquishyState extends State<Squishy> {
  bool _down = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown: widget.onTap == null ? null : (_) => setState(() => _down = true),
    onTapCancel: () => setState(() => _down = false),
    onTapUp: (_) => setState(() => _down = false),
    onTap: widget.onTap,
    child: AnimatedScale(
      scale: _down ? 0.95 : 1,
      duration: const Duration(milliseconds: 120),
      child: widget.child,
    ),
  );
}

/// Confetti that falls once over its child, e.g. for "Lernziel erreicht!".
class Confetti extends StatefulWidget {
  const Confetti({super.key, required this.child, this.active = true});

  final Widget child;
  final bool active;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  final _pieces = List.generate(60, (i) => _Piece(Random(i)));

  @override
  void initState() {
    super.initState();
    if (widget.active) _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      widget.child,
      if (widget.active)
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) => CustomPaint(painter: _ConfettiPainter(_pieces, _c.value)),
            ),
          ),
        ),
    ],
  );
}

class _Piece {
  _Piece(Random r)
    : x = r.nextDouble(),
      speed = 0.6 + r.nextDouble() * 0.8,
      drift = (r.nextDouble() - 0.5) * 0.3,
      size = 6 + r.nextDouble() * 6,
      spin = r.nextDouble() * pi * 4,
      color = _colors[r.nextInt(_colors.length)];

  static const _colors = [
    Color(0xFFFF6B6B),
    Color(0xFFFFC93C),
    Color(0xFF4F8EF7),
    Color(0xFF2EC4B6),
    Color(0xFFB57EDC),
  ];

  final double x, speed, drift, size, spin;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.t);

  final List<_Piece> pieces;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t == 0 || t == 1) return;
    final fade = t > 0.8 ? (1 - t) / 0.2 : 1.0;
    for (final p in pieces) {
      final y = (t * p.speed) * size.height * 1.2 - 20;
      final x = (p.x + p.drift * t) * size.width;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.spin * t);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.6),
        Paint()..color = p.color.withValues(alpha: fade),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
