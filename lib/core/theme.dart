import 'package:material_ui/material_ui.dart';

/// Bright, friendly theme with large touch targets for young children.
class LernzeitTheme {
  static const primary = Color(0xFF5B5BD6);
  static const background = Color(0xFFFFF8EC);
  static const success = Color(0xFF2FA84F);
  static const error = Color(0xFFE5484D);
  static const star = Color(0xFFFFB800);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: primary, surface: Colors.white);
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    return base.copyWith(
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(backgroundColor: background, elevation: 0, centerTitle: true),
      textTheme: base.textTheme.apply(
        bodyColor: const Color(0xFF2B2B3C),
        displayColor: const Color(0xFF2B2B3C),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 56),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
