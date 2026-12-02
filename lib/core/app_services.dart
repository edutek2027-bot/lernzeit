import 'package:http/http.dart' as http;

import '../data/content_bundle.dart';
import '../data/curriculum_repository.dart';
import '../data/database.dart';
import '../data/progress_repository.dart';
import '../data/story_repository.dart';
import '../data/word_pack_repository.dart';
import '../services/audio_service.dart';
import '../services/badge_service.dart';
import '../services/content_sync.dart';
import '../services/media_cache.dart';
import '../services/media_file_store.dart';
import '../services/pronunciation_service.dart';
import '../services/share_service.dart';
import '../services/speech_service.dart';
import '../services/story_player.dart';
import 'app_state.dart';
import 'config.dart';
import 'platform_storage.dart';

/// All long-lived services, created once at start-up and shared through
/// [AppScope]. Tests build them with in-memory fakes via [AppServices.new].
class AppServices {
  AppServices({
    required this.database,
    required this.speech,
    required this.audio,
    required this.media,
    required this.stories,
    required this.wordPacks,
    required this.courses,
    required this.weeks,
    required this.progress,
    required this.badges,
    required this.pronunciation,
    required this.storyEngines,
    required this.contentSync,
    ShareService? sharing,
  }) : sharing = sharing ?? ShareService();

  /// Wires the real implementations for the current platform.
  static Future<AppServices> create(AppState state) async {
    final (database, store) = await openPlatformStorage();
    final services = AppServices.withStorage(
      state: state,
      database: database,
      store: store,
      speech: SpeechService(),
      audio: AudioService(settings: () => state.sound),
      client: http.Client(),
    );
    await services.progress.refresh();
    return services;
  }

  /// Builds the services around an already opened database.
  factory AppServices.withStorage({
    required AppState state,
    required AppDatabase database,
    required MediaFileStore? store,
    required SpeechService speech,
    required AudioService audio,
    required http.Client client,
    StoryEngineFactory Function(SpeechService, MediaCache)? engines,
    ShareService? sharing,
    String contentBaseUrl = AppConfig.contentBaseUrl,
  }) {
    final media = MediaCache(database: database, client: client, store: store);
    final bundle = ContentBundle();
    final progress = ProgressRepository(database);
    final stories = StoryRepository(database, bundle: bundle);
    final wordPacks = WordPackRepository(database, bundle: bundle);
    final courses = CourseRepository(database, bundle: bundle);
    final weeks = WeekTopicRepository(database, bundle: bundle);
    return AppServices(
      sharing: sharing,
      database: database,
      speech: speech,
      audio: audio,
      media: media,
      stories: stories,
      wordPacks: wordPacks,
      courses: courses,
      weeks: weeks,
      progress: progress,
      badges: BadgeService(database: database, progress: progress, state: () => state),
      pronunciation: PronunciationService(speech: speech, media: media),
      storyEngines: (engines ?? (s, m) => StoryEngineFactory(speech: s, media: m))(speech, media),
      contentSync: ContentSyncService(
        database: database,
        client: client,
        stories: stories,
        wordPacks: wordPacks,
        courses: courses,
        weeks: weeks,
        baseUrl: contentBaseUrl,
        supportedSchema: AppConfig.supportedContentSchema,
      ),
    );
  }

  final AppDatabase database;
  final SpeechService speech;
  final AudioService audio;
  final MediaCache media;
  final StoryRepository stories;
  final WordPackRepository wordPacks;

  /// Curriculum: courses (subject × grade × school year) and their weekly
  /// topics with Lernmaterial, Übungen and Shorts.
  final CourseRepository courses;
  final WeekTopicRepository weeks;
  final ProgressRepository progress;
  final BadgeService badges;
  final PronunciationService pronunciation;

  /// Installs content the founder published after this app version.
  final ContentSyncService contentSync;
  final StoryEngineFactory storyEngines;

  /// Share sheet and opening research links.
  final ShareService sharing;
}
