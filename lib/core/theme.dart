import 'package:material_ui/material_ui.dart';

import '../models/profile.dart';
import '../models/user_style.dart';

/// Builds the app's [ThemeData] from the child's personal [UserStyle] and
/// school stage ([AgeLevel]).
///
/// * Primary (6–10): vibrant colours, very round shapes, big buttons.
/// * Secondary (11–14): calmer tonal colours, tighter radii, regular sizes.
///
/// Screens must take colours from `Theme.of(context).colorScheme` (never
/// hard-coded white/black) so every palette works in light and dark mode.
class LernzeitTheme {
  // Semantic colours that keep their meaning in every theme.
  static const success = Color(0xFF2FA84F);
  static const error = Color(0xFFE5484D);
  static const star = Color(0xFFFFB800);

  static ThemeData build({
    required ThemePalette palette,
    required Brightness brightness,
    AppFont font = AppFont.standard,
    AgeLevel level = AgeLevel.primary,
  }) {
    final primary = level == AgeLevel.primary;
    final dark = brightness == Brightness.dark;
    final background = dark ? palette.darkBackground : palette.lightBackground;

    final scheme = ColorScheme.fromSeed(
      seedColor: palette.seed,
      brightness: brightness,
      dynamicSchemeVariant: primary ? DynamicSchemeVariant.vibrant : DynamicSchemeVariant.tonalSpot,
    ).copyWith(surface: dark ? Color.lerp(background, Colors.white, 0.06) : Colors.white);

    final radius = primary ? 24.0 : 14.0;
    final buttonRadius = primary ? 20.0 : 12.0;
    final buttonHeight = primary ? 56.0 : 48.0;

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      fontFamily: font.fontFamily,
    );

    return base.copyWith(
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: Size(64, buttonHeight),
          textStyle: TextStyle(
            fontSize: primary ? 20 : 17,
            fontWeight: FontWeight.w700,
            fontFamily: font.fontFamily,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(buttonRadius)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: Size(64, buttonHeight),
          textStyle: TextStyle(
            fontSize: primary ? 18 : 16,
            fontWeight: FontWeight.w600,
            fontFamily: font.fontFamily,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(buttonRadius)),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(buttonRadius)),
      ),
      chipTheme: base.chipTheme.copyWith(
        labelStyle: TextStyle(fontFamily: font.fontFamily, color: scheme.onSurface),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
