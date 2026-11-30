/// The child's profile. Only a first name (or nickname) and an emoji avatar
/// are stored, and only on the device.
class Profile {
  const Profile({required this.name, required this.avatar});

  final String name;
  final String avatar;

  static const avatars = ['🦊', '🐼', '🐨', '🐯', '🦁', '🐸', '🦎', '🐵', '🐧', '🦄'];

  /// Maximum length of the name to keep the UI tidy.
  static const maxNameLength = 20;

  Map<String, String> toJson() => {'name': name, 'avatar': avatar};

  static Profile? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final name = json['name'];
    final avatar = json['avatar'];
    if (name is! String || avatar is! String || name.trim().isEmpty) {
      return null;
    }
    return Profile(name: name, avatar: avatar);
  }
}
