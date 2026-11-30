import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Colour themes a child can pick. Each palette provides a seed colour for the
/// Material colour scheme plus hand-tuned page backgrounds for light and dark.
enum ThemePalette {
  classic(
    emoji: '🌈',
    seed: Color(0xFF5B5BD6),
    lightBackground: Color(0xFFFFF8EC),
    darkBackground: Color(0xFF1B1A26),
  ),
  forest(
    emoji: '🌲',
    seed: Color(0xFF2E7D4F),
    lightBackground: Color(0xFFF1F7EE),
    darkBackground: Color(0xFF111C15),
  ),
  space(
    emoji: '🚀',
    seed: Color(0xFF6C4BD8),
    lightBackground: Color(0xFFF0EEFB),
    darkBackground: Color(0xFF0F0E1F),
  ),
  ocean(
    emoji: '🐳',
    seed: Color(0xFF0A84C6),
    lightBackground: Color(0xFFEAF6FB),
    darkBackground: Color(0xFF0B1A24),
  ),
  pastel(
    emoji: '🌸',
    seed: Color(0xFFD9779F),
    lightBackground: Color(0xFFFFF1F5),
    darkBackground: Color(0xFF231A20),
  );

  const ThemePalette({
    required this.emoji,
    required this.seed,
    required this.lightBackground,
    required this.darkBackground,
  });

  final String emoji;
  final Color seed;
  final Color lightBackground;
  final Color darkBackground;

  String label(AppLocalizations l) => switch (this) {
    ThemePalette.classic => l.paletteClassic,
    ThemePalette.forest => l.paletteForest,
    ThemePalette.space => l.paletteSpace,
    ThemePalette.ocean => l.paletteOcean,
    ThemePalette.pastel => l.palettePastel,
  };
}

/// Light / dark preference. [system] follows the device setting.
enum AppearanceMode {
  system(ThemeMode.system),
  light(ThemeMode.light),
  dark(ThemeMode.dark);

  const AppearanceMode(this.themeMode);

  final ThemeMode themeMode;

  String label(AppLocalizations l) => switch (this) {
    AppearanceMode.system => l.appearanceSystem,
    AppearanceMode.light => l.appearanceLight,
    AppearanceMode.dark => l.appearanceDark,
  };
}

/// Reading-friendly fonts. All fonts are bundled with the app (offline) and
/// cover Turkish and German characters.
enum AppFont {
  /// The platform default (Roboto on Android/web, San Francisco on iOS).
  standard(null),

  /// Andika by SIL: designed for beginning readers, with clear, distinct
  /// letter shapes (single-storey a and g) like primary-school print.
  school('Andika'),

  /// OpenDyslexic: weighted letter bottoms help some dyslexic readers.
  dyslexic('OpenDyslexic');

  const AppFont(this.fontFamily);

  final String? fontFamily;

  String label(AppLocalizations l) => switch (this) {
    AppFont.standard => l.fontStandard,
    AppFont.school => l.fontSchool,
    AppFont.dyslexic => l.fontDyslexic,
  };
}

/// Text size multiplier applied on top of the device's accessibility setting.
enum TextSizeOption {
  small(0.9),
  normal(1.0),
  large(1.15),
  extraLarge(1.3);

  const TextSizeOption(this.factor);

  final double factor;

  String label(AppLocalizations l) => switch (this) {
    TextSizeOption.small => l.textSizeSmall,
    TextSizeOption.normal => l.textSizeNormal,
    TextSizeOption.large => l.textSizeLarge,
    TextSizeOption.extraLarge => l.textSizeExtraLarge,
  };
}

/// The child's personal look & feel. Immutable; use [copyWith] to change it.
@immutable
class UserStyle {
  const UserStyle({
    this.palette = ThemePalette.classic,
    this.appearance = AppearanceMode.light,
    this.font = AppFont.standard,
    this.textSize = TextSizeOption.normal,
  });

  final ThemePalette palette;
  final AppearanceMode appearance;
  final AppFont font;
  final TextSizeOption textSize;

  UserStyle copyWith({
    ThemePalette? palette,
    AppearanceMode? appearance,
    AppFont? font,
    TextSizeOption? textSize,
  }) => UserStyle(
    palette: palette ?? this.palette,
    appearance: appearance ?? this.appearance,
    font: font ?? this.font,
    textSize: textSize ?? this.textSize,
  );

  Map<String, String> toJson() => {
    'palette': palette.name,
    'appearance': appearance.name,
    'font': font.name,
    'textSize': textSize.name,
  };

  /// Tolerant parser: unknown or missing values fall back to defaults, so a
  /// future app version can add options without breaking older data.
  factory UserStyle.fromJson(Map<String, dynamic>? json) {
    T pick<T extends Enum>(List<T> values, Object? name, T fallback) =>
        values.where((v) => v.name == name).firstOrNull ?? fallback;
    const d = UserStyle();
    if (json == null) return d;
    return UserStyle(
      palette: pick(ThemePalette.values, json['palette'], d.palette),
      appearance: pick(AppearanceMode.values, json['appearance'], d.appearance),
      font: pick(AppFont.values, json['font'], d.font),
      textSize: pick(TextSizeOption.values, json['textSize'], d.textSize),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is UserStyle &&
      other.palette == palette &&
      other.appearance == appearance &&
      other.font == font &&
      other.textSize == textSize;

  @override
  int get hashCode => Object.hash(palette, appearance, font, textSize);
}
