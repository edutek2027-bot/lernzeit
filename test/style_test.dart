import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/app.dart';
import 'package:lernzeit/core/app_state.dart';
import 'package:lernzeit/core/theme.dart';
import 'package:lernzeit/models/profile.dart';
import 'package:lernzeit/models/sound_settings.dart';
import 'package:lernzeit/models/user_style.dart';
import 'package:lernzeit/services/speech_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// WCAG contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  double lum(Color c) {
    double ch(double v) => v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
  }

  final l1 = lum(a), l2 = lum(b);
  return (math.max(l1, l2) + 0.05) / (math.min(l1, l2) + 0.05);
}

void main() {
  group('UserStyle', () {
    test('round-trips through JSON', () {
      const style = UserStyle(
        palette: ThemePalette.ocean,
        appearance: AppearanceMode.dark,
        font: AppFont.dyslexic,
        textSize: TextSizeOption.large,
      );
      expect(UserStyle.fromJson(style.toJson()), style);
    });

    test('unknown or missing values fall back to defaults', () {
      final style = UserStyle.fromJson({'palette': 'volcano', 'font': 42});
      expect(style, const UserStyle());
      expect(UserStyle.fromJson(null), const UserStyle());
    });
  });

  group('Profile level', () {
    test('profiles saved before levels existed are primary', () {
      final p = Profile.fromJson({'name': 'Elif', 'avatar': '🦊'})!;
      expect(p.level, AgeLevel.primary);
    });

    test('level is stored and restored', () {
      const p = Profile(name: 'Can', avatar: '🐨', level: AgeLevel.secondary);
      expect(Profile.fromJson(p.toJson())!.level, AgeLevel.secondary);
    });
  });

  group('AppState style & sound', () {
    Future<AppState> load(Map<String, Object> values) async {
      SharedPreferences.setMockInitialValues(values);
      return AppState.load(await SharedPreferences.getInstance());
    }

    test('style persists across restarts', () async {
      final state = await load({});
      await state.setStyle(const UserStyle(palette: ThemePalette.forest, font: AppFont.school));
      final again = await AppState.load(await SharedPreferences.getInstance());
      expect(again.style.palette, ThemePalette.forest);
      expect(again.style.font, AppFont.school);
    });

    test('legacy "sound" flag migrates to SoundSettings.readAloud', () async {
      final state = await load({'sound': false});
      expect(state.soundEnabled, isFalse);
      expect(state.sound.music, isTrue);
      await state.setSound(state.sound.copyWith(effects: false));
      final again = await AppState.load(await SharedPreferences.getInstance());
      expect(again.sound, const SoundSettings(readAloud: false, effects: false));
    });

    test('deleteAllData resets style', () async {
      final state = await load({});
      await state.setStyle(const UserStyle(palette: ThemePalette.space));
      await state.deleteAllData();
      expect(state.style, const UserStyle());
    });
  });

  group('LernzeitTheme', () {
    test('every palette, brightness, level and font builds a readable theme', () {
      for (final palette in ThemePalette.values) {
        for (final brightness in Brightness.values) {
          for (final level in AgeLevel.values) {
            for (final font in AppFont.values) {
              final theme = LernzeitTheme.build(
                palette: palette,
                brightness: brightness,
                level: level,
                font: font,
              );
              final s = theme.colorScheme;
              final where = '$palette $brightness $level $font';
              expect(theme.brightness, brightness, reason: where);
              if (font.fontFamily != null) {
                expect(theme.textTheme.bodyMedium?.fontFamily, font.fontFamily, reason: where);
              }
              // Body text on page background and on cards must be readable.
              expect(
                contrast(s.onSurface, theme.scaffoldBackgroundColor),
                greaterThan(7),
                reason: where,
              );
              expect(contrast(s.onSurface, s.surface), greaterThan(7), reason: where);
              expect(contrast(s.onPrimary, s.primary), greaterThan(4.5), reason: where);
            }
          }
        }
      }
    });

    test('primary level is rounder than secondary', () {
      double radius(AgeLevel level) {
        final shape =
            LernzeitTheme.build(
                  palette: ThemePalette.classic,
                  brightness: Brightness.light,
                  level: level,
                ).cardTheme.shape
                as RoundedRectangleBorder;
        return (shape.borderRadius as BorderRadius).topLeft.x;
      }

      expect(radius(AgeLevel.primary), greaterThan(radius(AgeLevel.secondary)));
    });
  });

  testWidgets('child can change theme, brightness, font and text size', (tester) async {
    SharedPreferences.setMockInitialValues({
      'language': 'en',
      'profile': '{"name":"Mia","avatar":"🦊"}',
    });
    final state = await AppState.load(await SharedPreferences.getInstance());
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(LernzeitApp(state: state, speech: SilentSpeechService()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profileButton')));
    await tester.pumpAndSettle();
    expect(find.text('My profile'), findsOneWidget);

    Future<void> tapKey(String key) async {
      final finder = find.byKey(Key(key));
      await tester.scrollUntilVisible(finder, 150, scrollable: find.byType(Scrollable).first);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tapKey('styleAvatar_🐨');
    expect(state.profile!.avatar, '🐨');

    await tapKey('palette_ocean');
    expect(state.style.palette, ThemePalette.ocean);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(state.style.appearance, AppearanceMode.dark);
    final context = tester.element(find.byType(Scaffold).last);
    expect(Theme.of(context).brightness, Brightness.dark);

    await tapKey('font_dyslexic');
    expect(state.style.font, AppFont.dyslexic);

    await tapKey('textSize_extraLarge');
    expect(state.style.textSize, TextSizeOption.extraLarge);
    expect(MediaQuery.textScalerOf(tester.element(find.byType(Scaffold).last)).scale(10), 13);

    final nameField = find.byKey(const Key('profileNameField'));
    await tester.scrollUntilVisible(nameField, -150, scrollable: find.byType(Scrollable).first);
    await tester.enterText(nameField, 'Mia Rose');
    await tester.pump();
    expect(state.profile!.name, 'Mia Rose');
  });
}
