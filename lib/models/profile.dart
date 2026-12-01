import 'school_grade.dart';

/// School stage of the child. The whole app is built so that a future
/// "secondary" (middle school, 11–14) update can switch to a more mature
/// theme, harder content and longer texts without a data migration.
enum AgeLevel {
  /// Primary school, 6–10 years: big buttons, playful theme, read-aloud.
  primary,

  /// Middle school, 11–14 years: calmer theme, denser layouts.
  secondary,
}

/// The child's profile. Only a first name (or nickname), an emoji avatar and
/// the school grade are stored, and only on the device.
class Profile {
  /// When a [grade] is given, [level] always follows it (VS → primary,
  /// NMS → secondary), so the two can never disagree.
  Profile({required this.name, required this.avatar, AgeLevel level = AgeLevel.primary, this.grade})
    : level = grade?.stage ?? level;

  final String name;
  final String avatar;
  final AgeLevel level;

  /// Austrian school grade (VS 1–4, NMS 1–4); null until it is chosen.
  final SchoolGrade? grade;

  static const avatars = ['🦊', '🐼', '🐨', '🐯', '🦁', '🐸', '🦎', '🐵', '🐧', '🦄'];

  /// Maximum length of the name to keep the UI tidy.
  static const maxNameLength = 20;

  /// Changing [level] by hand clears a grade of the other stage.
  Profile copyWith({String? name, String? avatar, AgeLevel? level, SchoolGrade? grade}) {
    final newGrade = grade ?? (level == null || level == this.grade?.stage ? this.grade : null);
    return Profile(
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      level: level ?? this.level,
      grade: newGrade,
    );
  }

  Map<String, String> toJson() => {
    'name': name,
    'avatar': avatar,
    'level': level.name,
    if (grade != null) 'grade': grade!.name,
  };

  static Profile? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final name = json['name'];
    final avatar = json['avatar'];
    if (name is! String || avatar is! String || name.trim().isEmpty) {
      return null;
    }
    // Profiles saved before levels / grades existed are primary-school ones.
    final level =
        AgeLevel.values.where((l) => l.name == json['level']).firstOrNull ?? AgeLevel.primary;
    return Profile(
      name: name,
      avatar: avatar,
      level: level,
      grade: SchoolGrade.byName(json['grade']),
    );
  }
}
