import 'dart:math';
import 'dart:ui' show Offset, Size;

/// Letter shapes for tracing ("Nachspuren"), in the Vierliniensystem of a
/// school notebook: y = 0 is the top line (capitals, ascenders), 0.5 the
/// middle line, 1 the base line and 1.4 the bottom line (descenders).
///
/// Every stroke is drawn in writing direction, in the order children learn
/// it (Druckschrift): a child has to start at the green dot and follow the
/// arrow. Strokes are polylines sampled from lines and arcs.
class TraceStroke {
  const TraceStroke(this.points);

  /// Points along the stroke, about [traceStep] apart. A single point is a dot
  /// (i, j, ä …): touching it is enough.
  final List<Offset> points;

  bool get isDot => points.length == 1;
}

/// The strokes of one or more letters side by side ("Sch", "ei").
class TraceLayout {
  const TraceLayout(this.text, this.strokes, this.width);

  final String text;
  final List<TraceStroke> strokes;
  final double width;

  int get totalPoints => strokes.fold(0, (n, s) => n + s.points.length);

  static const gap = 0.22;

  /// The layout of [text], or null if a letter has no tracing shape.
  static TraceLayout? of(String text) {
    final strokes = <TraceStroke>[];
    var x = 0.0;
    for (final ch in text.split('')) {
      final g = _glyphs[ch];
      if (g == null) return null;
      for (final s in g.strokes) {
        strokes.add(TraceStroke([for (final p in s) p + Offset(x, 0)]));
      }
      x += g.width + gap;
    }
    return TraceLayout(text, strokes, max(0, x - gap));
  }

  static bool supports(String text) => text.split('').every(_glyphs.containsKey);
}

/// Where a [TraceLayout] sits on a canvas of [size]: from y = -0.4 (dots
/// above capitals) to 1.55, centred, at most 230 px per line unit.
class TraceFit {
  factory TraceFit(Size size, TraceLayout layout) {
    final scale = min(min(size.width / (layout.width + 0.7), size.height / 1.95), 230.0);
    return TraceFit._(
      scale,
      Offset(
        (size.width - layout.width * scale) / 2,
        (size.height - 1.95 * scale) / 2 + 0.4 * scale,
      ),
    );
  }

  const TraceFit._(this.scale, this.origin);

  final double scale;
  final Offset origin;

  Offset toPx(Offset u) => origin + u * scale;
  Offset toUnits(Offset px) => (px - origin) / scale;
}

/// Follows a finger along a [TraceLayout], stroke by stroke.
///
/// The finger has to start near the next point of the current stroke (the
/// green dot) and stay near the line. Leaving the line counts as a slip and
/// the child continues from where it was. Progress is never lost.
class Tracer {
  Tracer(this.layout, {this.tolerance = 0.15});

  final TraceLayout layout;

  /// How far (in line units) the finger may be from the line.
  final double tolerance;

  int stroke = 0;
  int point = 0;
  int slips = 0;
  bool _active = false;

  bool get done => stroke >= layout.strokes.length;
  bool get active => _active;
  TraceStroke? get current => done ? null : layout.strokes[stroke];

  /// The point where the finger should go on: the green dot.
  Offset? get next => current?.points[point];

  /// Direction hint: a point a bit further along the current stroke.
  Offset? get ahead {
    final c = current;
    if (c == null || c.isDot) return null;
    return c.points[min(point + 4, c.points.length - 1)];
  }

  /// Share of the whole layout that has been traced (0 … 1).
  double get progress {
    var n = 0;
    for (var i = 0; i < min(stroke, layout.strokes.length); i++) {
      n += layout.strokes[i].points.length;
    }
    if (!done) n += point;
    return layout.totalPoints == 0 ? 1 : n / layout.totalPoints;
  }

  /// Finger down at [p]. Returns false if it was not at the green dot.
  bool down(Offset p) {
    if (done) return false;
    if ((p - next!).distance > tolerance * 1.6) return false;
    _active = true;
    _advance(p);
    return true;
  }

  void move(Offset p) {
    if (!_active || done) return;
    _advance(p);
    if (!_active || done) return;
    final pts = current!.points;
    var nearest = double.infinity;
    for (var j = max(0, point - 3); j < min(pts.length, point + 8); j++) {
      nearest = min(nearest, (p - pts[j]).distance);
    }
    if (nearest > tolerance * 2.2) {
      // Off the line: count once, then start again at the green dot.
      slips++;
      _active = false;
    }
  }

  void up() => _active = false;

  void _advance(Offset p) {
    final pts = current!.points;
    if (pts.length == 1) {
      _finishStroke(p);
      return;
    }
    var best = point;
    for (var j = point + 1; j < min(pts.length, point + 7); j++) {
      if ((p - pts[j]).distance <= tolerance) best = j;
    }
    point = best;
    if (point == pts.length - 1) _finishStroke(p);
  }

  void _finishStroke(Offset p) {
    stroke++;
    point = 0;
    // The next stroke may start right where this one ended (B, P, R …).
    _active = !done && (p - next!).distance <= tolerance && !current!.isDot;
  }
}

// ---------------------------------------------------------------------------
// Shapes
// ---------------------------------------------------------------------------

const traceStep = 0.04;

class _Glyph {
  const _Glyph(this.width, this.strokes);
  final double width;
  final List<List<Offset>> strokes;
}

typedef _Seg = List<Offset>;

/// A straight line from (x1, y1) to (x2, y2).
_Seg _l(double x1, double y1, double x2, double y2) {
  final a = Offset(x1, y1), b = Offset(x2, y2);
  final n = max(1, ((b - a).distance / traceStep).ceil());
  return [for (var i = 0; i <= n; i++) Offset.lerp(a, b, i / n)!];
}

/// An arc around (cx, cy) with radii rx, ry from [start] degrees, [sweep]
/// degrees on (positive: clockwise on screen; 0° is 3 o'clock, -90° 12).
_Seg _a(double cx, double cy, double rx, double ry, double start, double sweep) {
  final len = (sweep.abs() / 360) * 2 * pi * (rx + ry) / 2;
  final n = max(2, (len / traceStep).ceil());
  return [
    for (var i = 0; i <= n; i++)
      Offset(
        cx + rx * cos((start + sweep * i / n) * pi / 180),
        cy + ry * sin((start + sweep * i / n) * pi / 180),
      ),
  ];
}

/// One stroke from segments drawn without lifting the finger.
List<Offset> _s(List<_Seg> segs) {
  final out = <Offset>[];
  for (final s in segs) {
    out.addAll(out.isEmpty ? s : s.skip(1));
  }
  return out;
}

List<Offset> _dot(double x, double y) => [Offset(x, y)];

// Small letters: x-height between 0.5 and 1.
final _circle = _s([_a(0.25, 0.75, 0.25, 0.25, -60, -360)]);
final _arch = _s([_a(0.25, 0.72, 0.25, 0.22, 180, 180), _l(0.5, 0.72, 0.5, 1)]);

final Map<String, _Glyph> _glyphs = {
  // Capitals
  'A': _Glyph(0.8, [_l(0.4, 0, 0, 1), _l(0.4, 0, 0.8, 1), _l(0.17, 0.62, 0.63, 0.62)]),
  'B': _Glyph(0.65, [
    _l(0, 0, 0, 1),
    _s([
      _l(0, 0, 0.33, 0),
      _a(0.33, 0.25, 0.25, 0.25, -90, 180),
      _l(0.33, 0.5, 0, 0.5),
      _l(0, 0.5, 0.38, 0.5),
      _a(0.38, 0.75, 0.25, 0.25, -90, 180),
      _l(0.38, 1, 0, 1),
    ]),
  ]),
  'C': _Glyph(0.75, [
    _s([_a(0.45, 0.5, 0.4, 0.5, -40, -280)]),
  ]),
  'D': _Glyph(0.72, [
    _l(0, 0, 0, 1),
    _s([_l(0, 0, 0.25, 0), _a(0.25, 0.5, 0.45, 0.5, -90, 180), _l(0.25, 1, 0, 1)]),
  ]),
  'E': _Glyph(0.6, [_l(0, 0, 0, 1), _l(0, 0, 0.6, 0), _l(0, 0.5, 0.5, 0.5), _l(0, 1, 0.6, 1)]),
  'F': _Glyph(0.6, [_l(0, 0, 0, 1), _l(0, 0, 0.6, 0), _l(0, 0.5, 0.5, 0.5)]),
  'G': _Glyph(0.85, [
    _s([_a(0.45, 0.5, 0.4, 0.5, -40, -320), _l(0.85, 0.5, 0.5, 0.5)]),
  ]),
  'H': _Glyph(0.62, [_l(0, 0, 0, 1), _l(0.62, 0, 0.62, 1), _l(0, 0.5, 0.62, 0.5)]),
  'I': _Glyph(0.1, [_l(0.05, 0, 0.05, 1)]),
  'J': _Glyph(0.5, [
    _s([_l(0.45, 0, 0.45, 0.75), _a(0.225, 0.75, 0.225, 0.25, 0, 180)]),
  ]),
  'K': _Glyph(0.6, [
    _l(0, 0, 0, 1),
    _s([_l(0.6, 0, 0.04, 0.52), _l(0.04, 0.52, 0.6, 1)]),
  ]),
  'L': _Glyph(0.55, [
    _s([_l(0, 0, 0, 1), _l(0, 1, 0.55, 1)]),
  ]),
  'M': _Glyph(0.8, [
    _l(0, 0, 0, 1),
    _s([_l(0, 0, 0.4, 0.62), _l(0.4, 0.62, 0.8, 0), _l(0.8, 0, 0.8, 1)]),
  ]),
  'N': _Glyph(0.65, [
    _l(0, 0, 0, 1),
    _s([_l(0, 0, 0.65, 1), _l(0.65, 1, 0.65, 0)]),
  ]),
  'O': _Glyph(0.8, [
    _s([_a(0.4, 0.5, 0.4, 0.5, -90, -360)]),
  ]),
  'P': _Glyph(0.62, [
    _l(0, 0, 0, 1),
    _s([_l(0, 0, 0.35, 0), _a(0.35, 0.27, 0.27, 0.27, -90, 180), _l(0.35, 0.54, 0, 0.54)]),
  ]),
  'Q': _Glyph(0.85, [
    _s([_a(0.4, 0.5, 0.4, 0.5, -90, -360)]),
    _l(0.5, 0.7, 0.85, 1.05),
  ]),
  'R': _Glyph(0.62, [
    _l(0, 0, 0, 1),
    _s([_l(0, 0, 0.35, 0), _a(0.35, 0.27, 0.27, 0.27, -90, 180), _l(0.35, 0.54, 0, 0.54)]),
    _l(0.22, 0.54, 0.62, 1),
  ]),
  'S': _Glyph(0.6, [
    _s([_a(0.3, 0.25, 0.27, 0.25, -20, -250), _a(0.3, 0.75, 0.3, 0.25, -90, 250)]),
  ]),
  'T': _Glyph(0.7, [_l(0.35, 0, 0.35, 1), _l(0, 0, 0.7, 0)]),
  'U': _Glyph(0.62, [
    _s([_l(0, 0, 0, 0.65), _a(0.31, 0.65, 0.31, 0.35, 180, -180), _l(0.62, 0.65, 0.62, 0)]),
  ]),
  'V': _Glyph(0.7, [
    _s([_l(0, 0, 0.35, 1), _l(0.35, 1, 0.7, 0)]),
  ]),
  'W': _Glyph(1, [
    _s([_l(0, 0, 0.25, 1), _l(0.25, 1, 0.5, 0.35), _l(0.5, 0.35, 0.75, 1), _l(0.75, 1, 1, 0)]),
  ]),
  'X': _Glyph(0.65, [_l(0, 0, 0.65, 1), _l(0.65, 0, 0, 1)]),
  'Y': _Glyph(0.7, [
    _l(0, 0, 0.35, 0.5),
    _s([_l(0.7, 0, 0.35, 0.5), _l(0.35, 0.5, 0.35, 1)]),
  ]),
  'Z': _Glyph(0.65, [
    _s([_l(0, 0, 0.65, 0), _l(0.65, 0, 0, 1), _l(0, 1, 0.65, 1)]),
  ]),
  'Ä': _Glyph(0.8, [
    _l(0.4, 0, 0, 1),
    _l(0.4, 0, 0.8, 1),
    _l(0.17, 0.62, 0.63, 0.62),
    _dot(0.25, -0.18),
    _dot(0.55, -0.18),
  ]),
  'Ö': _Glyph(0.8, [
    _s([_a(0.4, 0.5, 0.4, 0.5, -90, -360)]),
    _dot(0.25, -0.18),
    _dot(0.55, -0.18),
  ]),
  'Ü': _Glyph(0.62, [
    _s([_l(0, 0, 0, 0.65), _a(0.31, 0.65, 0.31, 0.35, 180, -180), _l(0.62, 0.65, 0.62, 0)]),
    _dot(0.16, -0.18),
    _dot(0.46, -0.18),
  ]),

  // Small letters
  'a': _Glyph(0.5, [_circle, _l(0.5, 0.5, 0.5, 1)]),
  'b': _Glyph(0.5, [
    _l(0, 0, 0, 1),
    _s([_a(0.25, 0.75, 0.25, 0.25, 180, 360)]),
  ]),
  'c': _Glyph(0.5, [
    _s([_a(0.27, 0.75, 0.25, 0.25, -40, -280)]),
  ]),
  'd': _Glyph(0.5, [_circle, _l(0.5, 0, 0.5, 1)]),
  'e': _Glyph(0.5, [
    _s([_l(0.02, 0.75, 0.5, 0.75), _a(0.26, 0.75, 0.24, 0.25, 0, -310)]),
  ]),
  'f': _Glyph(0.52, [
    _s([_a(0.36, 0.16, 0.16, 0.16, -20, -160), _l(0.2, 0.16, 0.2, 1)]),
    _l(0, 0.5, 0.42, 0.5),
  ]),
  'g': _Glyph(0.5, [
    _circle,
    _s([_l(0.5, 0.5, 0.5, 1.2), _a(0.25, 1.2, 0.25, 0.2, 0, 180)]),
  ]),
  'h': _Glyph(0.5, [_l(0, 0, 0, 1), _arch]),
  'i': _Glyph(0.1, [_l(0.05, 0.5, 0.05, 1), _dot(0.05, 0.3)]),
  'j': _Glyph(0.3, [
    _s([_l(0.25, 0.5, 0.25, 1.2), _a(0.1, 1.2, 0.15, 0.2, 0, 180)]),
    _dot(0.25, 0.3),
  ]),
  'k': _Glyph(0.45, [
    _l(0, 0, 0, 1),
    _s([_l(0.45, 0.5, 0.03, 0.78), _l(0.03, 0.78, 0.45, 1)]),
  ]),
  'l': _Glyph(0.1, [_l(0.05, 0, 0.05, 1)]),
  'm': _Glyph(0.8, [
    _l(0, 0.5, 0, 1),
    _s([_a(0.2, 0.7, 0.2, 0.2, 180, 180), _l(0.4, 0.7, 0.4, 1)]),
    _s([_a(0.6, 0.7, 0.2, 0.2, 180, 180), _l(0.8, 0.7, 0.8, 1)]),
  ]),
  'n': _Glyph(0.5, [_l(0, 0.5, 0, 1), _arch]),
  'o': _Glyph(0.5, [
    _s([_a(0.25, 0.75, 0.25, 0.25, -90, -360)]),
  ]),
  'p': _Glyph(0.5, [
    _l(0, 0.5, 0, 1.4),
    _s([_a(0.25, 0.75, 0.25, 0.25, 180, 360)]),
  ]),
  'q': _Glyph(0.5, [_circle, _l(0.5, 0.5, 0.5, 1.4)]),
  'r': _Glyph(0.4, [
    _l(0, 0.5, 0, 1),
    _s([_a(0.25, 0.72, 0.25, 0.22, 180, 110)]),
  ]),
  's': _Glyph(0.45, [
    _s([_a(0.22, 0.625, 0.2, 0.125, -20, -250), _a(0.22, 0.875, 0.22, 0.125, -90, 250)]),
  ]),
  't': _Glyph(0.4, [
    _s([_l(0.15, 0.15, 0.15, 0.9), _a(0.3, 0.9, 0.15, 0.1, 180, -120)]),
    _l(0, 0.5, 0.36, 0.5),
  ]),
  'u': _Glyph(0.5, [
    _s([_l(0, 0.5, 0, 0.78), _a(0.25, 0.78, 0.25, 0.22, 180, -180), _l(0.5, 0.78, 0.5, 0.5)]),
    _l(0.5, 0.5, 0.5, 1),
  ]),
  'v': _Glyph(0.5, [
    _s([_l(0, 0.5, 0.25, 1), _l(0.25, 1, 0.5, 0.5)]),
  ]),
  'w': _Glyph(0.72, [
    _s([
      _l(0, 0.5, 0.18, 1),
      _l(0.18, 1, 0.36, 0.65),
      _l(0.36, 0.65, 0.54, 1),
      _l(0.54, 1, 0.72, 0.5),
    ]),
  ]),
  'x': _Glyph(0.45, [_l(0, 0.5, 0.45, 1), _l(0.45, 0.5, 0, 1)]),
  'y': _Glyph(0.5, [_l(0, 0.5, 0.25, 1), _l(0.5, 0.5, 0.1, 1.4)]),
  'z': _Glyph(0.45, [
    _s([_l(0, 0.5, 0.45, 0.5), _l(0.45, 0.5, 0, 1), _l(0, 1, 0.45, 1)]),
  ]),
  'ä': _Glyph(0.5, [_circle, _l(0.5, 0.5, 0.5, 1), _dot(0.12, 0.3), _dot(0.38, 0.3)]),
  'ö': _Glyph(0.5, [
    _s([_a(0.25, 0.75, 0.25, 0.25, -90, -360)]),
    _dot(0.12, 0.3),
    _dot(0.38, 0.3),
  ]),
  'ü': _Glyph(0.5, [
    _s([_l(0, 0.5, 0, 0.78), _a(0.25, 0.78, 0.25, 0.22, 180, -180), _l(0.5, 0.78, 0.5, 0.5)]),
    _l(0.5, 0.5, 0.5, 1),
    _dot(0.12, 0.3),
    _dot(0.38, 0.3),
  ]),
  'ß': _Glyph(0.5, [
    _s([
      _l(0, 1, 0, 0.22),
      _a(0.2, 0.22, 0.2, 0.2, 180, 180),
      _l(0.4, 0.22, 0.16, 0.47),
      _a(0.2, 0.73, 0.26, 0.26, -90, 180),
      _l(0.2, 0.99, 0.06, 0.95),
    ]),
  ]),
};
