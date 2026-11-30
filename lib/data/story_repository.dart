import '../models/profile.dart';
import '../models/story.dart';
import 'content_bundle.dart';
import 'content_repository.dart';
import 'database.dart';

/// The story library: bundled stories plus stories published later.
class StoryRepository extends ContentRepository<Story> {
  StoryRepository(AppDatabase database, {ContentBundle? bundle})
    : super(database, bundle ?? ContentBundle(), table: 'stories', section: 'stories');

  @override
  Story parse(Object? json, StorySource source) => Story.fromJson(json, source: source);
  @override
  String idOf(Story item) => item.id;
  @override
  int versionOf(Story item) => item.version;
  @override
  Map<String, Object?> toJson(Story item) => item.toJson();
  @override
  Map<String, Object?> extraColumns(Story? item) => {'language': item?.language ?? ''};

  /// Visible stories, optionally filtered by language and school stage,
  /// sorted by minimum age and title.
  Future<List<Story>> stories({String? language, AgeLevel? level}) async {
    final list =
        (await allItems())
            .where((s) => language == null || s.language == language)
            .where((s) => level == null || s.levels.contains(level))
            .toList()
          ..sort((a, b) {
            final age = a.minAge.compareTo(b.minAge);
            return age != 0 ? age : a.title.compareTo(b.title);
          });
    return list;
  }

  Future<Story?> byId(String id) async => (await allItems()).where((s) => s.id == id).firstOrNull;
}
