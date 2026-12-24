import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// How the panda feels: waving hello, cheering (both arms up), encouraging
/// after a mistake ("you can do it!") or asleep (screen-time break).
enum MascotMood { happy, cheer, encourage, sleepy }

/// The learning panda who accompanies the children: drawn (not an emoji) so
/// it looks the same on every device. It blinks and moves now and then.
class Mascot extends StatefulWidget {
  const Mascot({super.key, this.size = 110, this.mood = MascotMood.happy});

  final double size;
  final MascotMood mood;

  /// The panda's mood after a round with [stars] (0–3).
  static MascotMood forStars(int stars) => switch (stars) {
    3 => MascotMood.cheer,
    >= 1 => MascotMood.happy,
    _ => MascotMood.encourage,
  };

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> with SingleTickerProviderStateMixin {
  // A limited number of loops, so the screen settles (tests, battery).
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..repeat(count: 6);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _c,
      builder: (_, _) => CustomPaint(
        size: Size(widget.size, widget.size * 1.1),
        painter: _PandaPainter(t: _c.value, mood: widget.mood),
      ),
    ),
  );
}

class _PandaPainter extends CustomPainter {
  _PandaPainter({required this.t, required this.mood});

  /// Animation time 0 … 1 (one loop).
  final double t;
  final MascotMood mood;

  static const _black = Color(0xFF2B2B33);
  static const _white = Color(0xFFFFFFFF);
  static const _line = Color(0xFFD8D8E0);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    Offset p(double x, double y) => Offset(x * w, y * w);
    final black = Paint()..color = _black;
    final white = Paint()..color = _white;
    final outline = Paint()
      ..color = _line
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.012;

    // Arm angles (0 = hanging down; ±2.4 = raised) and a little bounce.
    final wave = t < 0.5 ? sin(t * 2 * pi * 3) * 0.45 : 0.0;
    final jump = sin(t * 2 * pi * 4);
    final (leftArm, rightArm) = switch (mood) {
      MascotMood.happy => (0.5, -2.4 + wave),
      MascotMood.cheer => (2.4 + jump * 0.25, -2.4 - jump * 0.25),
      MascotMood.encourage => (0.5, -2.8 + sin(t * 2 * pi * 2) * 0.12),
      MascotMood.sleepy => (0.35, -0.35),
    };
    if (mood == MascotMood.cheer) canvas.translate(0, -jump.abs() * w * 0.05);
    if (mood == MascotMood.sleepy) {
      // Slow breathing.
      final b = 1 + sin(t * 2 * pi) * 0.015;
      canvas.translate(w / 2, w);
      canvas.scale(b, b);
      canvas.translate(-w / 2, -w);
    }
    // Blinking: eyes close briefly near the end of each loop.
    final open = (t > 0.86 && t < 0.92) ? 0.15 : 1.0;
    final closedEyes = mood == MascotMood.cheer || mood == MascotMood.sleepy;

    // Body and arms.
    final body = Rect.fromCenter(center: p(0.5, 0.98), width: w * 0.62, height: w * 0.42);
    canvas.drawOval(body, white);
    canvas.drawOval(body, outline);
    canvas.save();
    canvas.translate(p(0.27, 0.86).dx, p(0.27, 0.86).dy);
    canvas.rotate(leftArm);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(-w * 0.07, 0, w * 0.14, w * 0.24), Radius.circular(w)),
      black,
    );
    canvas.restore();
    canvas.save();
    canvas.translate(p(0.74, 0.84).dx, p(0.74, 0.84).dy);
    canvas.rotate(rightArm);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(-w * 0.07, 0, w * 0.14, w * 0.26), Radius.circular(w)),
      black,
    );
    canvas.restore();

    // Ears, head.
    canvas.drawCircle(p(0.2, 0.17), w * 0.13, black);
    canvas.drawCircle(p(0.8, 0.17), w * 0.13, black);
    final head = Rect.fromCenter(center: p(0.5, 0.44), width: w * 0.8, height: w * 0.68);
    canvas.drawOval(head, white);
    canvas.drawOval(head, outline);

    // Eye patches, eyes.
    for (final (x, a) in [(0.34, 0.45), (0.66, -0.45)]) {
      canvas.save();
      canvas.translate(p(x, 0.44).dx, p(x, 0.44).dy);
      canvas.rotate(a);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: w * 0.19, height: w * 0.26),
        black,
      );
      canvas.restore();
      final eye = p(x + (x < 0.5 ? 0.01 : -0.01), 0.42);
      if (closedEyes) {
        // ^ ^ when cheering, ‿ ‿ when asleep.
        canvas.drawArc(
          Rect.fromCenter(center: eye, width: w * 0.09, height: w * 0.07),
          mood == MascotMood.cheer ? pi : 0,
          pi,
          false,
          Paint()
            ..color = _white
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.022
            ..strokeCap = StrokeCap.round,
        );
        continue;
      }
      canvas.drawOval(
        Rect.fromCenter(center: eye, width: w * 0.09, height: w * 0.09 * open),
        white,
      );
      if (open == 1.0) canvas.drawCircle(eye + Offset(0, w * 0.006), w * 0.026, black);
    }

    // Cheeks, nose, smile.
    final cheek = Paint()..color = const Color(0xFFFF8FA3).withValues(alpha: 0.55);
    canvas.drawCircle(p(0.25, 0.57), w * 0.05, cheek);
    canvas.drawCircle(p(0.75, 0.57), w * 0.05, cheek);
    canvas.drawOval(
      Rect.fromCenter(center: p(0.5, 0.54), width: w * 0.1, height: w * 0.065),
      black,
    );
    final smile = Paint()
      ..color = _black
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.022
      ..strokeCap = StrokeCap.round;
    if (mood == MascotMood.cheer) {
      // Big open laugh with a pink tongue.
      final mouth = Rect.fromCenter(center: p(0.5, 0.6), width: w * 0.17, height: w * 0.13);
      canvas.drawArc(mouth, 0, pi, true, black);
      canvas.drawArc(
        Rect.fromCenter(center: p(0.5, 0.645), width: w * 0.09, height: w * 0.05),
        0,
        pi,
        true,
        Paint()..color = const Color(0xFFFF7A90),
      );
      return;
    }
    if (mood == MascotMood.sleepy) {
      canvas.drawCircle(p(0.5, 0.615), w * 0.022, smile);
      // Floating "z z".
      for (final (i, z) in [(0, 0.06), (1, 0.085)].indexed) {
        final rise = (t + i * 0.5) % 1;
        final tp = TextPainter(
          text: TextSpan(
            text: 'z',
            style: TextStyle(
              color: const Color(0xFF8AB6F9).withValues(alpha: 1 - rise),
              fontSize: w * z.$2 * 2.6,
              fontWeight: FontWeight.w900,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, p(0.84 + rise * 0.1, 0.18 - rise * 0.16));
      }
      return;
    }
    canvas.drawArc(
      Rect.fromCenter(center: p(0.45, 0.59), width: w * 0.1, height: w * 0.08),
      0.2,
      pi * 0.8,
      false,
      smile,
    );
    canvas.drawArc(
      Rect.fromCenter(center: p(0.55, 0.59), width: w * 0.1, height: w * 0.08),
      0,
      pi * 0.8,
      false,
      smile,
    );
  }

  @override
  bool shouldRepaint(_PandaPainter old) => old.t != t || old.mood != mood;
}

/// A speech bubble pointing left, towards the mascot.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _BubblePainter(scheme.surface, scheme.outlineVariant),
      child: Padding(padding: const EdgeInsets.fromLTRB(26, 14, 16, 14), child: child),
    );
  }
}

class _BubblePainter extends CustomPainter {
  _BubblePainter(this.fill, this.border);

  final Color fill;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    const tail = 10.0;
    final r = RRect.fromRectAndRadius(
      Rect.fromLTWH(tail, 0, size.width - tail, size.height),
      const Radius.circular(22),
    );
    final mid = size.height * 0.55;
    final path = Path.combine(
      PathOperation.union,
      Path()..addRRect(r),
      Path()
        ..moveTo(tail + 2, mid - 9)
        ..lineTo(0, mid + 4)
        ..lineTo(tail + 2, mid + 7)
        ..close(),
    );
    canvas.drawShadow(path, Colors.black26, 3, false);
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_BubblePainter old) => old.fill != fill || old.border != border;
}
