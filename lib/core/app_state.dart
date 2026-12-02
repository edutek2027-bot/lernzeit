import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/profile.dart';
import '../models/sound_settings.dart';
import '../models/story.dart' show storyLanguages;
import '../models/subject.dart';
import '../models/user_style.dart';
import '../services/pin_service.dart';

/// Central, persisted app state. Everything is stored locally on the device
/// with [SharedPreferences]; nothing leaves the device.
class AppState extends ChangeNotifier {
  AppState._(this._prefs, this._clock);

  static const supportedLanguages = ['tr', 'de', 'en'];
  static const dailyLimitOptions = [0, 15, 30, 45, 60, 90];
  static const maxPinAttempts = 5;
  static const pinLockDuration = Duration(seconds: 30);

  static const _kProfile = 'profile';
  static const _kLanguage = 'language';
  static const _kLegacySound = 'sound'; // bool, before SoundSettings existed
  static const _kSoundSettings = 'sound_settings';
  static const _kStyle = 'style';
  static const _kStoryLanguage = 'story_language';
  static const _kWordLanguage = 'word_language';
  static const _kCurriculumLanguage = 'curriculum_language';
  static const _kSubject = 'subject';
  static const _kDailyLimit = 'daily_limit_minutes';
  static const _kUsageDate = 'usage_date';
  static const _kUsageSeconds = 'usage_seconds';
  static const _kStars = 'stars';
  static const _kPinSalt = 'pin_salt';
  static const _kPinHash = 'pin_hash';

  final SharedPreferences _prefs;
  final DateTime Function() _clock;

  Profile? _profile;
  String? _language;
  SoundSettings _sound = const SoundSettings();
  UserStyle _style = const UserStyle();
  String _storyLanguage = 'de';
  String _wordLanguage = 'de';
  String _curriculumLanguage = 'de';
  String? _subject;
  int _dailyLimitMinutes = 0;
  String _usageDate = '';
  int _usageSeconds = 0;
  final Map<String, int> _stars = {};
  bool _parentSessionActive = false;
  int _failedPinAttempts = 0;
  DateTime? _pinLockedUntil;

  static Future<AppState> load(SharedPreferences prefs, {DateTime Function()? clock}) async {
    final state = AppState._(prefs, clock ?? DateTime.now);
    state._read();
    return state;
  }

  void _read() {
    try {
      final raw = _prefs.getString(_kProfile);
      _profile = raw == null ? null : Profile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      _profile = null;
    }
    _subject = _prefs.getString(_kSubject);
    final lang = _prefs.getString(_kLanguage);
    _language = supportedLanguages.contains(lang) ? lang : null;
    _sound = SoundSettings.fromJson(_decode(_kSoundSettings));
    final legacySound = _prefs.getBool(_kLegacySound);
    if (_prefs.getString(_kSoundSettings) == null && legacySound != null) {
      _sound = _sound.copyWith(readAloud: legacySound);
    }
    _style = UserStyle.fromJson(_decode(_kStyle));
    final storyLanguage = _prefs.getString(_kStoryLanguage);
    _storyLanguage = storyLanguages.contains(storyLanguage) ? storyLanguage! : 'de';
    final curriculumLanguage = _prefs.getString(_kCurriculumLanguage);
    _curriculumLanguage = storyLanguages.contains(curriculumLanguage) ? curriculumLanguage! : 'de';
    final wordLanguage = _prefs.getString(_kWordLanguage);
    _wordLanguage = storyLanguages.contains(wordLanguage) ? wordLanguage! : 'de';
    final limit = _prefs.getInt(_kDailyLimit) ?? 0;
    _dailyLimitMinutes = dailyLimitOptions.contains(limit) ? limit : 0;
    _usageDate = _prefs.getString(_kUsageDate) ?? '';
    _usageSeconds = _prefs.getInt(_kUsageSeconds) ?? 0;
    _stars.clear();
    try {
      final raw = _prefs.getString(_kStars);
      if (raw != null) {
        (jsonDecode(raw) as Map<String, dynamic>).forEach((k, v) {
          if (v is int) _stars[k] = v.clamp(0, 3);
        });
      }
    } catch (_) {}
    _rollUsageDay();
  }

  /// Reads a JSON object from preferences; corrupt data yields null.
  Map<String, dynamic>? _decode(String key) {
    try {
      final raw = _prefs.getString(key);
      return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------- profile

  Profile? get profile => _profile;
  bool get hasProfile => _profile != null;

  Future<void> saveProfile(Profile profile) async {
    _profile = profile;
    await _prefs.setString(_kProfile, jsonEncode(profile.toJson()));
    notifyListeners();
  }

  // --------------------------------------------------------------- settings

  /// The chosen UI language code, or null to follow the device language.
  String? get language => _language;

  Future<void> setLanguage(String code) async {
    if (!supportedLanguages.contains(code)) return;
    _language = code;
    await _prefs.setString(_kLanguage, code);
    notifyListeners();
  }

  SoundSettings get sound => _sound;

  /// Whether questions and words are read aloud (text-to-speech).
  bool get soundEnabled => _sound.readAloud;

  Future<void> setSoundEnabled(bool value) => setSound(_sound.copyWith(readAloud: value));

  Future<void> setSound(SoundSettings value) async {
    _sound = value;
    await _prefs.setString(_kSoundSettings, jsonEncode(value.toJson()));
    await _prefs.remove(_kLegacySound);
    notifyListeners();
  }

  // ---------------------------------------------------------------- stories

  /// Language of the story library. German first: it is the main learning
  /// language, Turkish and English can be chosen.
  String get storyLanguage => _storyLanguage;

  Future<void> setStoryLanguage(String code) async {
    if (!storyLanguages.contains(code) || code == _storyLanguage) return;
    _storyLanguage = code;
    await _prefs.setString(_kStoryLanguage, code);
    notifyListeners();
  }

  /// Language of curriculum texts (Lernmaterial, Übungen). German by default,
  /// because lessons in Austria are in German; Turkish/English as help.
  String get curriculumLanguage => _curriculumLanguage;

  Future<void> setCurriculumLanguage(String code) async {
    if (!storyLanguages.contains(code) || code == _curriculumLanguage) return;
    _curriculumLanguage = code;
    await _prefs.setString(_kCurriculumLanguage, code);
    notifyListeners();
  }

  /// What the child chose to learn on "Was möchtest du lernen?": a
  /// [Subject] name ("religion" first), "all" for the full overview, or
  /// null when not chosen yet.
  String? get subject => _subject;

  Future<void> setSubject(String? value) async {
    if (value == _subject) return;
    _subject = value;
    if (value == null) {
      await _prefs.remove(_kSubject);
    } else {
      await _prefs.setString(_kSubject, value);
    }
    notifyListeners();
  }

  /// Today's date (from the injectable clock, so tests can fix the date).
  DateTime get today => _clock();

  /// Language the child learns in the memory game (German by default).
  String get wordLanguage => _wordLanguage;

  Future<void> setWordLanguage(String code) async {
    if (!storyLanguages.contains(code) || code == _wordLanguage) return;
    _wordLanguage = code;
    await _prefs.setString(_kWordLanguage, code);
    notifyListeners();
  }

  // ------------------------------------------------------------------ style

  /// The child's personal look: colour theme, light/dark, font, text size.
  UserStyle get style => _style;

  Future<void> setStyle(UserStyle value) async {
    if (value == _style) return;
    _style = value;
    await _prefs.setString(_kStyle, jsonEncode(value.toJson()));
    notifyListeners();
  }

  // ------------------------------------------------------------ screen time

  int get dailyLimitMinutes => _dailyLimitMinutes;

  Future<void> setDailyLimit(int minutes) async {
    if (!dailyLimitOptions.contains(minutes)) return;
    _dailyLimitMinutes = minutes;
    await _prefs.setInt(_kDailyLimit, minutes);
    notifyListeners();
  }

  int get usedMinutesToday {
    _rollUsageDay();
    return _usageSeconds ~/ 60;
  }

  bool get isTimeUp {
    _rollUsageDay();
    return _dailyLimitMinutes > 0 && _usageSeconds >= _dailyLimitMinutes * 60;
  }

  /// Whether the break screen should cover the app right now.
  bool get showBreak => hasProfile && isTimeUp && !_parentSessionActive;

  String _today() {
    final d = _clock();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  void _rollUsageDay() {
    final today = _today();
    if (_usageDate != today) {
      _usageDate = today;
      _usageSeconds = 0;
    }
  }

  Future<void> addUsage(int seconds) async {
    if (seconds <= 0 || _parentSessionActive) return;
    final wasTimeUp = isTimeUp;
    _usageSeconds += seconds;
    await _prefs.setString(_kUsageDate, _usageDate);
    await _prefs.setInt(_kUsageSeconds, _usageSeconds);
    if (wasTimeUp != isTimeUp) notifyListeners();
  }

  // --------------------------------------------------------------- progress

  static String _key(Subject s, int level) => '${s.name}:$level';

  int starsFor(Subject subject, int level) => _stars[_key(subject, level)] ?? 0;

  int subjectStars(Subject subject) =>
      [for (var l = 1; l <= subject.levelCount; l++) starsFor(subject, l)].fold(0, (a, b) => a + b);

  int get totalStars => Subject.values.fold(0, (sum, s) => sum + subjectStars(s));

  /// Number of quiz levels with at least one star (for badges).
  int get quizLevelsWithStars => _stars.values.where((s) => s > 0).length;

  bool isUnlocked(Subject subject, int level) => level == 1 || starsFor(subject, level - 1) > 0;

  /// Saves the result, keeping the best star count per level.
  Future<void> recordResult(Subject subject, int level, int stars) async {
    final key = _key(subject, level);
    if (stars <= (_stars[key] ?? 0)) return;
    _stars[key] = stars.clamp(0, 3);
    await _prefs.setString(_kStars, jsonEncode(_stars));
    notifyListeners();
  }

  Future<void> resetProgress() async {
    _stars.clear();
    await _prefs.remove(_kStars);
    notifyListeners();
  }

  /// Removes every piece of data Lernzeit has stored on the device.
  Future<void> deleteAllData() async {
    await _prefs.clear();
    _profile = null;
    _language = null;
    _sound = const SoundSettings();
    _style = const UserStyle();
    _storyLanguage = 'de';
    _wordLanguage = 'de';
    _curriculumLanguage = 'de';
    _dailyLimitMinutes = 0;
    _usageSeconds = 0;
    _stars.clear();
    _parentSessionActive = false;
    _failedPinAttempts = 0;
    _pinLockedUntil = null;
    notifyListeners();
  }

  // ------------------------------------------------------------ parent area

  bool get hasPin => _prefs.getString(_kPinHash) != null && _prefs.getString(_kPinSalt) != null;

  bool get parentSessionActive => _parentSessionActive;

  set parentSessionActive(bool value) {
    if (_parentSessionActive == value) return;
    _parentSessionActive = value;
    notifyListeners();
  }

  Future<void> setPin(String pin) async {
    if (!PinService.isValidPin(pin)) throw ArgumentError('PIN must be 4 digits');
    final salt = PinService.newSalt();
    await _prefs.setString(_kPinSalt, salt);
    await _prefs.setString(_kPinHash, PinService.hash(pin, salt));
    _failedPinAttempts = 0;
    _pinLockedUntil = null;
  }

  /// Remaining lock time after too many wrong PIN entries, or null.
  Duration? get pinLockRemaining {
    final until = _pinLockedUntil;
    if (until == null) return null;
    final remaining = until.difference(_clock());
    if (remaining <= Duration.zero) {
      _pinLockedUntil = null;
      return null;
    }
    return remaining;
  }

  bool verifyPin(String pin) {
    if (pinLockRemaining != null) return false;
    final salt = _prefs.getString(_kPinSalt);
    final hash = _prefs.getString(_kPinHash);
    if (salt == null || hash == null) return false;
    final ok = PinService.verify(pin, salt: salt, hash: hash);
    if (ok) {
      _failedPinAttempts = 0;
    } else if (++_failedPinAttempts >= maxPinAttempts) {
      _failedPinAttempts = 0;
      _pinLockedUntil = _clock().add(pinLockDuration);
    }
    return ok;
  }
}
