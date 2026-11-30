import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/core/app_state.dart';
import 'package:lernzeit/models/profile.dart';
import 'package:lernzeit/models/subject.dart';
import 'package:lernzeit/services/pin_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late DateTime now;
  DateTime clock() => now;

  Future<AppState> fresh([Map<String, Object> values = const {}]) async {
    SharedPreferences.setMockInitialValues(values);
    return AppState.load(await SharedPreferences.getInstance(), clock: clock);
  }

  setUp(() => now = DateTime(2026, 11, 30, 10));

  test('profile and settings persist across reloads', () async {
    final state = await fresh();
    expect(state.hasProfile, isFalse);
    await state.saveProfile(const Profile(name: 'Elif', avatar: '🦊'));
    await state.setLanguage('tr');
    await state.setSoundEnabled(false);
    await state.setDailyLimit(30);

    final reloaded = await AppState.load(await SharedPreferences.getInstance(), clock: clock);
    expect(reloaded.profile?.name, 'Elif');
    expect(reloaded.language, 'tr');
    expect(reloaded.soundEnabled, isFalse);
    expect(reloaded.dailyLimitMinutes, 30);
  });

  test('ignores invalid settings values', () async {
    final state = await fresh();
    await state.setLanguage('xx');
    await state.setDailyLimit(7);
    expect(state.language, isNull);
    expect(state.dailyLimitMinutes, 0);
  });

  test('keeps the best result and unlocks the next level', () async {
    final state = await fresh();
    expect(state.isUnlocked(Subject.math, 1), isTrue);
    expect(state.isUnlocked(Subject.math, 2), isFalse);

    await state.recordResult(Subject.math, 1, 2);
    await state.recordResult(Subject.math, 1, 1);
    expect(state.starsFor(Subject.math, 1), 2);
    expect(state.isUnlocked(Subject.math, 2), isTrue);

    await state.recordResult(Subject.math, 1, 3);
    await state.recordResult(Subject.german, 1, 1);
    expect(state.subjectStars(Subject.math), 3);
    expect(state.totalStars, 4);

    await state.resetProgress();
    expect(state.totalStars, 0);
  });

  test('daily limit triggers the break and resets the next day', () async {
    final state = await fresh();
    await state.saveProfile(const Profile(name: 'A', avatar: '🐼'));
    await state.setDailyLimit(15);
    await state.addUsage(14 * 60);
    expect(state.isTimeUp, isFalse);
    await state.addUsage(60);
    expect(state.isTimeUp, isTrue);
    expect(state.showBreak, isTrue);

    state.parentSessionActive = true;
    expect(state.showBreak, isFalse, reason: 'parents can still change settings');
    state.parentSessionActive = false;

    now = now.add(const Duration(days: 1));
    expect(state.isTimeUp, isFalse);
    expect(state.usedMinutesToday, 0);
  });

  test('no limit means no break', () async {
    final state = await fresh();
    await state.saveProfile(const Profile(name: 'A', avatar: '🐼'));
    await state.addUsage(5 * 60 * 60);
    expect(state.showBreak, isFalse);
  });

  test('PIN is stored hashed, verified and locked after repeated failures', () async {
    final state = await fresh();
    expect(state.hasPin, isFalse);
    await state.setPin('2580');
    expect(state.hasPin, isTrue);

    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys()) {
      expect(prefs.get(key).toString(), isNot(contains('2580')));
    }

    expect(state.verifyPin('2580'), isTrue);
    for (var i = 0; i < AppState.maxPinAttempts; i++) {
      expect(state.verifyPin('0000'), isFalse);
    }
    expect(state.pinLockRemaining, isNotNull);
    expect(state.verifyPin('2580'), isFalse, reason: 'locked');

    now = now.add(AppState.pinLockDuration + const Duration(seconds: 1));
    expect(state.verifyPin('2580'), isTrue);
  });

  test('setPin rejects invalid PINs', () async {
    final state = await fresh();
    expect(() => state.setPin('12a4'), throwsArgumentError);
    expect(PinService.isValidPin('12345'), isFalse);
  });

  test('deleteAllData wipes everything', () async {
    final state = await fresh();
    await state.saveProfile(const Profile(name: 'A', avatar: '🐼'));
    await state.recordResult(Subject.religion, 1, 3);
    await state.setPin('1111');
    await state.deleteAllData();
    expect(state.hasProfile, isFalse);
    expect(state.totalStars, 0);
    expect(state.hasPin, isFalse);
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
  });

  test('corrupt stored data does not crash loading', () async {
    final state = await fresh({'profile': '{not json', 'stars': '[1,2]'});
    expect(state.hasProfile, isFalse);
    expect(state.totalStars, 0);
  });
}
