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
/// the school stage are stored, and only on the device.
class Profile {
  const Profile({required this.name, required this.avatar, this.level = AgeLevel.primary});

  final String name;
  final String avatar;
  final AgeLevel level;

  static const avatars = ['🦊', '🐼', '🐨', '🐯', '🦁', '🐸', '🦎', '🐵', '🐧', '🦄'];

  /// Maximum length of the name to keep the UI tidy.
  static const maxNameLength = 20;

  Profile copyWith({String? name, String? avatar, AgeLevel? level}) =>
      Profile(name: name ?? this.name, avatar: avatar ?? this.avatar, level: level ?? this.level);

  Map<String, String> toJson() => {'name': name, 'avatar': avatar, 'level': level.name};

  static Profile? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final name = json['name'];
    final avatar = json['avatar'];
    if (name is! String || avatar is! String || name.trim().isEmpty) {
      return null;
    }
    // Profiles saved before levels existed are primary-school profiles.
    final level =
        AgeLevel.values.where((l) => l.name == json['level']).firstOrNull ?? AgeLevel.primary;
    return Profile(name: name, avatar: avatar, level: level);
  }
}
