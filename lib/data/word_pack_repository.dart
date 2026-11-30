import '../models/profile.dart';
import '../models/story.dart' show StorySource;
import '../models/word_pack.dart';
import 'content_bundle.dart';
import 'content_repository.dart';
import 'database.dart';

/// Word packs for the memory game: bundled plus published later.
class WordPackRepository extends ContentRepository<WordPack> {
  WordPackRepository(AppDatabase database, {ContentBundle? bundle})
    : super(database, bundle ?? ContentBundle(), table: 'word_packs', section: 'wordPacks');

  @override
  WordPack parse(Object? json, StorySource source) => WordPack.fromJson(json, source: source);
  @override
  String idOf(WordPack item) => item.id;
  @override
  int versionOf(WordPack item) => item.version;
  @override
  Map<String, Object?> toJson(WordPack item) => item.toJson();

  /// Visible packs for a school stage, in manifest order (bundled first).
  Future<List<WordPack>> packs({AgeLevel? level}) async => [
    for (final p in await allItems())
      if (level == null || p.levels.contains(level)) p,
  ];

  Future<WordPack?> byId(String id) async =>
      (await allItems()).where((p) => p.id == id).firstOrNull;
}
