import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/app_scope.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../models/subject.dart';
import 'level_screen.dart';
import 'profile_style_screen.dart';
import 'badges/badges_screen.dart';
import 'curriculum/course_list_screen.dart';
import 'memory/memory_pack_screen.dart';
import 'stories/story_library_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final profile = state.profile!;
    final text = Theme.of(context).textTheme;

    return HomeMusic(
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth > 700 ? 4 : 2;
              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          // Tapping the avatar opens "My profile" (style settings).
                          Tooltip(
                            message: l.editProfile,
                            child: InkWell(
                              key: const Key('profileButton'),
                              customBorder: const CircleBorder(),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(builder: (_) => const ProfileStyleScreen()),
                              ),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  CircleAvatar(
                                    radius: 32,
                                    backgroundColor: Theme.of(context).colorScheme.surface,
                                    child: Text(
                                      profile.avatar,
                                      style: const TextStyle(fontSize: 36),
                                    ),
                                  ),
                                  Positioned(
                                    right: -2,
                                    bottom: -2,
                                    child: CircleAvatar(
                                      radius: 12,
                                      backgroundColor: Theme.of(context).colorScheme.primary,
                                      child: Icon(
                                        Icons.brush_rounded,
                                        size: 14,
                                        color: Theme.of(context).colorScheme.onPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.helloName(profile.name),
                                  style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Row(
                                  children: [
                                    const Icon(Icons.star_rounded, color: LernzeitTheme.star),
                                    const SizedBox(width: 4),
                                    // Quiz stars + stars from stories and memory games.
                                    Flexible(
                                      child: ListenableBuilder(
                                        listenable: AppScope.servicesOf(context).progress,
                                        builder: (context, _) => Text(
                                          l.starCount(
                                            state.totalStars +
                                                AppScope.servicesOf(context)
                                                    .progress
                                                    .cachedTotalStars,
                                          ),
                                          style: text.titleMedium,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Quick music on/off for the child.
                          IconButton(
                            key: const Key('musicButton'),
                            visualDensity: VisualDensity.compact,
                            tooltip: state.sound.music ? l.musicOff : l.musicOn,
                            iconSize: 28,
                            icon: Icon(
                              state.sound.music
                                  ? Icons.music_note_rounded
                                  : Icons.music_off_rounded,
                            ),
                            onPressed: () =>
                                state.setSound(state.sound.copyWith(music: !state.sound.music)),
                          ),
                          IconButton(
                            key: const Key('badgesButton'),
                            visualDensity: VisualDensity.compact,
                            tooltip: l.badgesTitle,
                            iconSize: 28,
                            icon: const Text('🏅', style: TextStyle(fontSize: 26)),
                            onPressed: () => Navigator.of(
                              context,
                            ).push(MaterialPageRoute<void>(builder: (_) => const BadgesScreen())),
                          ),
                          IconButton(
                            key: const Key('parentButton'),
                            visualDensity: VisualDensity.compact,
                            tooltip: l.parentArea,
                            iconSize: 28,
                            icon: const Icon(Icons.lock_outline_rounded),
                            onPressed: () => openParentArea(state),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    sliver: SliverToBoxAdapter(
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _FeatureCard(
                                key: const Key('storiesButton'),
                                emoji: '📖',
                                title: l.storiesTitle,
                                subtitle: l.storiesSubtitle,
                                color: const Color(0xFFFF7A50),
                                open: () => const StoryLibraryScreen(),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _FeatureCard(
                                key: const Key('memoryButton'),
                                emoji: '🃏',
                                title: l.memoryTitle,
                                subtitle: l.memorySubtitle,
                                color: const Color(0xFF3FA796),
                                open: () => const MemoryPackScreen(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // School: weekly topics by the Austrian curriculum.
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    sliver: SliverToBoxAdapter(
                      child: _SchoolCard(
                        key: const Key('schoolButton'),
                        title: l.schoolTitle,
                        subtitle: l.schoolSubtitle,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    sliver: SliverToBoxAdapter(child: Text(l.whatToLearn, style: text.titleLarge)),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverGrid.count(
                      crossAxisCount: columns,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.85,
                      children: [for (final s in Subject.values) _SubjectCard(subject: s)],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Wide entry card for the school courses (Wochenthemen).
class _SchoolCard extends StatelessWidget {
  const _SchoolCard({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF5B5BD6),
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => const CourseListScreen())),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              const Text('🏫', style: TextStyle(fontSize: 40)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}

/// Entry card for a learning module (stories, memory game).
class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    super.key,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.open,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final Widget Function() open;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => open())),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 40)),
              const SizedBox(height: 6),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 13.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Plays background music while the home screen is visible and pauses it
/// when another screen is pushed on top.
class HomeMusic extends StatefulWidget {
  const HomeMusic({super.key, required this.child});

  final Widget child;

  @override
  State<HomeMusic> createState() => HomeMusicState();
}

class HomeMusicState extends State<HomeMusic> with RouteAware {
  ModalRoute<void>? _route;
  late final _audio = AppScope.servicesOf(context).audio;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _route && route is PageRoute) {
      if (_route != null) routeObserver.unsubscribe(this);
      _route = route;
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void didPush() => _audio.musicWanted = true;

  @override
  void didPopNext() => _audio.musicWanted = true;

  @override
  void didPushNext() => _audio.musicWanted = false;

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _audio.musicWanted = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _SubjectCard extends StatelessWidget {
  const _SubjectCard({required this.subject});

  final Subject subject;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final stars = state.subjectStars(subject);
    return Material(
      color: subject.color,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        key: Key('subject_${subject.name}'),
        borderRadius: BorderRadius.circular(28),
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => LevelScreen(subject: subject))),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(subject.emoji, style: const TextStyle(fontSize: 52)),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subject.title(l),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: stars / subject.maxStars,
                  minHeight: 10,
                  backgroundColor: Colors.white38,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '⭐ $stars / ${subject.maxStars}',
                maxLines: 1,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
