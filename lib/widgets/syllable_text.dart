import 'package:material_ui/material_ui.dart';

/// A word or short phrase in syllable colours (Silbenmethode): syllables
/// alternate blue and red, articles (der, die, das, ein, eine) are grey and
/// a bit smaller, so the child looks at the noun. Syllables are marked with
/// "-" in [text] ("die Ba-na-ne"); the marks are not shown.
class SyllableText extends StatelessWidget {
  const SyllableText(this.text, {super.key, this.fontSize = 40, this.plainColor});

  final String text;
  final double fontSize;

  /// Draws everything in one colour (e.g. white on a green answer button).
  final Color? plainColor;

  static const blue = Color(0xFF1E63D6);
  static const red = Color(0xFFD62E2E);
  static const _articles = {'der', 'die', 'das', 'ein', 'eine', 'the', 'a', 'an'};

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    final words = text.split(' ');
    for (final (i, w) in words.indexed) {
      if (i > 0) spans.add(const TextSpan(text: ' '));
      if (_articles.contains(w.toLowerCase()) && words.length > 1) {
        spans.add(
          TextSpan(
            text: w,
            style: TextStyle(
              color: plainColor ?? const Color(0xFF8A8A99),
              fontSize: fontSize * 0.7,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
        continue;
      }
      for (final (j, syl) in w.split('-').indexed) {
        spans.add(
          TextSpan(
            text: syl,
            style: TextStyle(color: plainColor ?? (j.isEven ? blue : red)),
          ),
        );
      }
    }
    return Text.rich(
      TextSpan(children: spans),
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w800, height: 1.2),
    );
  }
}
