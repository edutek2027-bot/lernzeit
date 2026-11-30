import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// The learning areas offered by Lernzeit.
enum Subject {
  math(emoji: '🔢', color: Color(0xFF4F8EF7), levelCount: 6),
  german(emoji: '🇩🇪', color: Color(0xFFF7B32B), levelCount: 5),
  english(emoji: '🇬🇧', color: Color(0xFF2EC4B6), levelCount: 5),
  religion(emoji: '🤲', color: Color(0xFFB57EDC), levelCount: 5);

  const Subject({required this.emoji, required this.color, required this.levelCount});

  final String emoji;
  final Color color;
  final int levelCount;

  /// Maximum stars a child can collect in this subject (3 per level).
  int get maxStars => levelCount * 3;

  String title(AppLocalizations l) => switch (this) {
    Subject.math => l.subjectMath,
    Subject.german => l.subjectGerman,
    Subject.english => l.subjectEnglish,
    Subject.religion => l.subjectValues,
  };

  /// Human readable title of a 1-based [level].
  String levelTitle(AppLocalizations l, int level) {
    switch (this) {
      case Subject.math:
        return [
          l.levelMath1,
          l.levelMath2,
          l.levelMath3,
          l.levelMath4,
          l.levelMath5,
          l.levelMath6,
        ][level - 1];
      case Subject.german:
      case Subject.english:
        return [l.levelVocab1, l.levelVocab2, l.levelVocab3, l.levelVocab4, l.levelVocab5][level -
            1];
      case Subject.religion:
        return [
          l.levelValues1,
          l.levelValues2,
          l.levelValues3,
          l.levelValues4,
          l.levelValues5,
        ][level - 1];
    }
  }
}
