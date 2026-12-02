import 'package:material_ui/material_ui.dart';

import '../../core/app_scope.dart';
import '../../core/theme.dart';
import '../../data/progress_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/story.dart';
import '../../services/content_sync.dart';
import '../../services/media_cache.dart';
import 'story_player_screen.dart';

/// Audio story library: language filter (German first), story cards with
/// age, length, completion star and offline download state.
///
/// With a [category] it is a subject shelf instead (e.g. the prophet stories
/// in Religious Education): only languages that have stories are offered, and
/// the child's own language is chosen first.
class StoryLibraryScreen extends StatefulWidget {
  const StoryLibraryScreen({super.key, this.category, this.title, this.emoji = '📖'});

  final String? category;
  final String? title;
  final String emoji;

  @override
  State<StoryLibraryScreen> createState() => _StoryLibraryScreenState();
}

class _StoryLibraryScreenState extends State<StoryLibraryScreen> {
  static const _languageLabels = {'de': '🇩🇪 Deutsch', 'tr': '🇹🇷 Türkçe', 'en': '🇬🇧 English'};

  Future<_LibraryData>? _data;
  String? _loadedFor;

  /// Language picked on a category shelf (general library uses AppState).
  String? _shelfLanguage;

  ContentSyncService? _sync;

  /// New stories arrived while the library is open: show them.
  void _onSync() {
    final result = _sync?.lastResult;
    if (mounted && !(_sync?.isRunning ?? true) && (result?.changed ?? false)) _reload();
  }

  @override
  void dispose() {
    _sync?.removeListener(_onSync);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync ??= AppScope.servicesOf(context).contentSync..addListener(_onSync);
    final state = AppScope.of(context);
    final key = '${state.storyLanguage}:${state.profile?.level.name}';
    if (key != _loadedFor) {
      _loadedFor = key;
      _reload();
    }
  }

  void _reload() {
    final state = AppScope.read(context);
    final services = AppScope.servicesOf(context);
    final ui = Localizations.localeOf(context).languageCode;
    final category = widget.category;
    _data = () async {
      List<Story> stories;
      var languages = storyLanguages;
      var language = state.storyLanguage;
      if (category == null) {
        stories = await services.stories.stories(language: language, level: state.profile?.level);
      } else {
        final all = await services.stories.stories(category: category, level: state.profile?.level);
        languages = [
          for (final code in storyLanguages)
            if (all.any((s) => s.language == code)) code,
        ];
        language = languages.contains(_shelfLanguage)
            ? _shelfLanguage!
            : (languages.contains(ui) ? ui : (languages.firstOrNull ?? ui));
        stories = [
          for (final s in all)
            if (s.language == language) s,
        ];
      }
      final progress = await services.progress.all(ProgressType.story);
      final downloaded = <String>{
        for (final s in stories)
          if (s.audioUrl != null && await services.media.isDownloaded(s.audioUrl!)) s.id,
      };
      return _LibraryData(stories, progress, downloaded, languages, language);
    }();
    setState(() {});
  }

  Future<void> _open(Story story) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => StoryPlayerScreen(story: story)));
    if (mounted) _reload();
  }

  Future<void> _download(Story story) async {
    final l = AppLocalizations.of(context);
    final media = AppScope.servicesOf(context).media;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await media.download(story.audioUrl!);
      if (mounted) _reload();
    } on MediaDownloadException {
      messenger.showSnackBar(SnackBar(content: Text(l.storyDownloadFailed)));
    }
  }

  Future<void> _removeDownload(Story story) async {
    await AppScope.servicesOf(context).media.remove(story.audioUrl!);
    if (mounted) _reload();
  }

  Widget _languageChips(List<String> codes, String selected, void Function(String) onSelected) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          for (final code in codes)
            ChoiceChip(
              key: Key('storyLang_$code'),
              label: Text(_languageLabels[code]!),
              selected: selected == code,
              onSelected: (_) => onSelected(code),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('${widget.emoji}  ${widget.title ?? l.storiesTitle}')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                if (widget.category == null)
                  _languageChips(storyLanguages, state.storyLanguage, state.setStoryLanguage),
                Expanded(
                  child: FutureBuilder<_LibraryData>(
                    future: _data,
                    builder: (context, snapshot) {
                      final data = snapshot.data;
                      if (data == null) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final shelfChips = widget.category != null && data.languages.length > 1
                          ? _languageChips(data.languages, data.language, (code) {
                              _shelfLanguage = code;
                              _reload();
                            })
                          : null;
                      if (data.stories.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Text(
                              l.storyNoneForLanguage,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        );
                      }
                      final list = ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: data.stories.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final story = data.stories[i];
                          return _StoryCard(
                            story: story,
                            completed: data.progress[story.id]?.completed ?? false,
                            downloaded: data.downloaded.contains(story.id),
                            onTap: () => _open(story),
                            onDownload: () => _download(story),
                            onRemoveDownload: () => _removeDownload(story),
                          );
                        },
                      );
                      return shelfChips == null
                          ? list
                          : Column(
                              children: [
                                shelfChips,
                                Expanded(child: list),
                              ],
                            );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LibraryData {
  _LibraryData(this.stories, this.progress, this.downloaded, this.languages, this.language);

  /// Languages offered as chips, and the one shown.
  final List<String> languages;
  final String language;

  final List<Story> stories;
  final Map<String, ProgressEntry> progress;
  final Set<String> downloaded;
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({
    required this.story,
    required this.completed,
    required this.downloaded,
    required this.onTap,
    required this.onDownload,
    required this.onRemoveDownload,
  });

  final Story story;
  final bool completed;
  final bool downloaded;
  final VoidCallback onTap;
  final VoidCallback onDownload;
  final VoidCallback onRemoveDownload;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final minutes = (story.estimatedDuration.inSeconds / 60).ceil();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('story_${story.id}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              StoryCover(story: story, size: 76),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      story.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${l.storyAges(story.minAge, story.maxAge)} · ${story.hasAudioFile ? '' : '~'}${l.storyMinutes(minutes)}',
                      style: text.bodyMedium,
                    ),
                    if (completed) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: LernzeitTheme.star, size: 20),
                          const SizedBox(width: 4),
                          Text(l.storyCompleted, style: text.labelLarge),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              _OfflineStatus(
                story: story,
                downloaded: downloaded,
                onDownload: onDownload,
                onRemove: onRemoveDownload,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows whether a story works offline and lets the user download it.
class _OfflineStatus extends StatelessWidget {
  const _OfflineStatus({
    required this.story,
    required this.downloaded,
    required this.onDownload,
    required this.onRemove,
  });

  final Story story;
  final bool downloaded;
  final VoidCallback onDownload;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final url = story.audioUrl;
    // Read by the device voice: always available offline.
    if (url == null) {
      return Tooltip(
        message: l.storyOnDevice,
        child: Icon(Icons.smartphone_rounded, color: scheme.outline, size: 24),
      );
    }
    final media = AppScope.servicesOf(context).media;
    if (!media.supported) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: media,
      builder: (context, _) {
        if (media.isDownloading(url)) {
          return SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              value: media.progressOf(url),
              semanticsLabel: l.storyDownloading,
            ),
          );
        }
        if (downloaded) {
          return PopupMenuButton<void>(
            tooltip: l.storyDownloaded,
            icon: Icon(Icons.download_done_rounded, color: scheme.primary, size: 28),
            itemBuilder: (_) => [
              PopupMenuItem(onTap: onRemove, child: Text(l.storyRemoveDownload)),
            ],
          );
        }
        return IconButton(
          key: Key('download_${story.id}'),
          tooltip: l.storyDownload,
          icon: const Icon(Icons.download_rounded, size: 28),
          onPressed: onDownload,
        );
      },
    );
  }
}

/// Story cover: the published image when available offline, otherwise the
/// emoji on the story's colour.
class StoryCover extends StatelessWidget {
  const StoryCover({super.key, required this.story, required this.size});

  final Story story;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: story.coverColor,
        borderRadius: BorderRadius.circular(size * 0.22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [story.coverColor, Color.lerp(story.coverColor, Colors.black, 0.25)!],
        ),
      ),
      child: Text(story.coverEmoji, style: TextStyle(fontSize: size * 0.5)),
    );
  }
}
