import 'package:material_ui/material_ui.dart';

import '../../core/app_scope.dart';
import '../../data/progress_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/memory_game.dart';
import '../../models/word_pack.dart';
import '../../services/content_sync.dart';
import '../../widgets/star_row.dart';
import 'memory_game_screen.dart';

/// Pick the language to learn (German first), a word pack and a board size.
class MemoryPackScreen extends StatefulWidget {
  const MemoryPackScreen({super.key});

  /// Progress id of a pack played on a board, e.g. "animals:medium".
  static String progressId(String packId, MemoryGrid grid) => '$packId:${grid.name}';

  @override
  State<MemoryPackScreen> createState() => _MemoryPackScreenState();
}

class _MemoryPackScreenState extends State<MemoryPackScreen> {
  static const _languageLabels = {'de': '🇩🇪 Deutsch', 'tr': '🇹🇷 Türkçe', 'en': '🇬🇧 English'};

  Future<(List<WordPack>, Map<String, ProgressEntry>)>? _data;

  ContentSyncService? _sync;

  /// New word packs arrived while this screen is open: show them.
  void _onSync() {
    final result = _sync?.lastResult;
    if (mounted && !(_sync?.isRunning ?? true) && (result?.changed ?? false)) {
      setState(() {
        _data = _load();
      });
    }
  }

  @override
  void dispose() {
    _sync?.removeListener(_onSync);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load();
    _sync ??= AppScope.servicesOf(context).contentSync..addListener(_onSync);
  }

  Future<(List<WordPack>, Map<String, ProgressEntry>)> _load() async {
    final services = AppScope.servicesOf(context);
    final level = AppScope.read(context).profile?.level;
    return (
      await services.wordPacks.packs(level: level),
      await services.progress.all(ProgressType.wordPack),
    );
  }

  Future<void> _choose(WordPack pack, Map<String, ProgressEntry> progress) async {
    final grid = await showModalBottomSheet<MemoryGrid>(
      context: context,
      showDragHandle: true,
      builder: (context) => _BoardPicker(pack: pack, progress: progress),
    );
    if (grid == null || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MemoryGameScreen(pack: pack, grid: grid),
      ),
    );
    if (mounted) {
      setState(() {
        _data = _load();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final ui = Localizations.localeOf(context).languageCode;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text('🃏  ${l.memoryTitle}')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: FutureBuilder(
              future: _data,
              builder: (context, snapshot) {
                final data = snapshot.data;
                if (data == null) return const Center(child: CircularProgressIndicator());
                final (packs, progress) = data;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    Text(
                      l.memoryLearnLanguage,
                      textAlign: TextAlign.center,
                      style: text.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final code in wordLanguages)
                          ChoiceChip(
                            key: Key('wordLang_$code'),
                            label: Text(_languageLabels[code]!),
                            selected: state.wordLanguage == code,
                            onSelected: (_) => state.setWordLanguage(code),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    for (final pack in packs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _PackTile(
                          pack: pack,
                          title: pack.title.resolve(ui),
                          sample: pack.words
                              .take(3)
                              .map((w) => w.inLanguage(state.wordLanguage))
                              .join(' · '),
                          bestStars: MemoryGrid.values
                              .map(
                                (g) =>
                                    progress[MemoryPackScreen.progressId(pack.id, g)]?.stars ?? 0,
                              )
                              .fold(0, (a, b) => a > b ? a : b),
                          onTap: () => _choose(pack, progress),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _PackTile extends StatelessWidget {
  const _PackTile({
    required this.pack,
    required this.title,
    required this.sample,
    required this.bestStars,
    required this.onTap,
  });

  final WordPack pack;
  final String title;
  final String sample;
  final int bestStars;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('pack_${pack.id}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 72,
                height: 72,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: pack.color,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(pack.iconEmoji, style: const TextStyle(fontSize: 38)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(
                      sample,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    StarRow(filled: bestStars, size: 20),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _BoardPicker extends StatelessWidget {
  const _BoardPicker({required this.pack, required this.progress});

  final WordPack pack;
  final Map<String, ProgressEntry> progress;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final labels = {
      MemoryGrid.small: l.memoryBoardEasy,
      MemoryGrid.medium: l.memoryBoardMedium,
      MemoryGrid.large: l.memoryBoardHard,
    };
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.memoryChooseBoard, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            for (final grid in MemoryGrid.values)
              if (pack.words.length >= grid.pairs)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OutlinedButton(
                    key: Key('board_${grid.name}'),
                    onPressed: () => Navigator.of(context).pop(grid),
                    child: Row(
                      children: [
                        Text(grid.label, style: const TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(width: 12),
                        Expanded(child: Text('${labels[grid]} · ${l.memoryCards(grid.cardCount)}')),
                        StarRow(
                          filled: progress[MemoryPackScreen.progressId(pack.id, grid)]?.stars ?? 0,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
