import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/app_scope.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../models/subject.dart';
import 'level_screen.dart';
import 'profile_style_screen.dart';
import 'stories/story_library_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final profile = state.profile!;
    final text = Theme.of(context).textTheme;

    return _HomeMusic(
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
                                    Text(l.starCount(state.totalStars), style: text.titleMedium),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            key: const Key('parentButton'),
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
                    sliver: SliverToBoxAdapter(child: _StoriesBanner()),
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

/// Wide entry card for the audio story library.
class _StoriesBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: const Color(0xFFFF7A50),
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        key: const Key('storiesButton'),
        borderRadius: BorderRadius.circular(28),
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => const StoryLibraryScreen())),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              const Text('📖', style: TextStyle(fontSize: 44)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.storiesTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      l.storiesSubtitle,
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                    ),
                  ],
                ),
              ),
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.white,
                child: Icon(Icons.headphones_rounded, color: scheme.primary),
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
class _HomeMusic extends StatefulWidget {
  const _HomeMusic({required this.child});

  final Widget child;

  @override
  State<_HomeMusic> createState() => _HomeMusicState();
}

class _HomeMusicState extends State<_HomeMusic> with RouteAware {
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
