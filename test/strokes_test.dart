import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/models/letters.dart';
import 'package:lernzeit/models/strokes.dart';

void main() {
  final course = LetterCourse.fromJson(
    (jsonDecode(File('assets/content/letters/de-vs1.json').readAsStringSync()) as Map).cast(),
  );

  /// Traces [layout] exactly along its strokes; returns the tracer.
  Tracer follow(TraceLayout layout) {
    final t = Tracer(layout);
    for (final st in layout.strokes) {
      expect(t.down(st.points.first), isTrue);
      for (final p in st.points.skip(1)) {
        t.move(p);
      }
      t.up();
    }
    return t;
  }

  test('every letter of the course can be traced', () {
    for (final u in course.letters) {
      expect(TraceLayout.supports(u.upper), isTrue, reason: u.upper);
      expect(TraceLayout.supports(u.lower), isTrue, reason: u.lower);
      expect(course.stationsOf(u), contains(LetterStation.trace), reason: u.upper);
    }
  });

  test('shapes stay inside the four lines', () {
    for (final ch in 'ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜabcdefghijklmnopqrstuvwxyzäöüß'.split('')) {
      final layout = TraceLayout.of(ch)!;
      for (final st in layout.strokes) {
        for (final p in st.points) {
          expect(p.dy, inInclusiveRange(-0.25, 1.45), reason: ch);
          expect(p.dx, inInclusiveRange(-0.05, layout.width + 0.05), reason: ch);
        }
      }
      // Capitals reach the top line, small letters (but b d f h k l t ß)
      // start at the middle line.
      final top = layout.strokes
          .where((s) => !s.isDot)
          .expand((s) => s.points)
          .map((p) => p.dy)
          .reduce((a, b) => a < b ? a : b);
      final tall = ch.toUpperCase() == ch && ch != 'ß' || 'bdfhkltß'.contains(ch);
      expect(top, tall ? lessThan(0.2) : greaterThan(0.45), reason: ch);
    }
  });

  test('following the strokes in writing direction finishes without slips', () {
    for (final u in course.letters) {
      for (final text in {u.upper, u.lower}) {
        final t = follow(TraceLayout.of(text)!);
        expect(t.done, isTrue, reason: text);
        expect(t.slips, 0, reason: text);
        expect(t.progress, 1);
      }
    }
  });

  test('the finger has to start at the green dot', () {
    final t = Tracer(TraceLayout.of('L')!);
    // L starts at the top; the bottom-right end is wrong.
    expect(t.down(const Offset(0.55, 1)), isFalse);
    expect(t.active, isFalse);
    expect(t.down(const Offset(0, 0)), isTrue);
  });

  test('tracing backwards does not count', () {
    final layout = TraceLayout.of('l')!;
    final t = Tracer(layout);
    final pts = layout.strokes.single.points.reversed.toList();
    t.down(pts.first);
    for (final p in pts) {
      t.move(p);
    }
    expect(t.done, isFalse);
    expect(t.progress, 0);
  });

  test('leaving the line is a slip; the child continues where it was', () {
    final layout = TraceLayout.of('I')!;
    final pts = layout.strokes.single.points;
    final t = Tracer(layout);
    t.down(pts.first);
    for (final p in pts.take(10)) {
      t.move(p);
    }
    final reached = t.point;
    t.move(pts[10] + const Offset(0.8, 0));
    expect(t.slips, 1);
    expect(t.active, isFalse);
    t.move(pts[11]);
    expect(t.point, reached, reason: 'no progress while lifted off the line');
    expect(t.down(pts[reached]), isTrue);
    for (final p in pts.skip(reached)) {
      t.move(p);
    }
    expect(t.done, isTrue);
    expect(t.slips, 1);
  });

  test('dots are tapped (i, ä)', () {
    final t = follow(TraceLayout.of('ä')!);
    expect(t.done, isTrue);
    expect(TraceLayout.of('i')!.strokes.last.isDot, isTrue);
  });

  test('a group is traced letter by letter, side by side', () {
    final sch = TraceLayout.of('Sch')!;
    expect(
      sch.strokes.length,
      [for (final c in 'Sch'.split('')) ...TraceLayout.of(c)!.strokes].length,
    );
    expect(sch.width, greaterThan(1.4));
    expect(follow(sch).done, isTrue);
  });
}
