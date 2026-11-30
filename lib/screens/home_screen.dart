import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/app_scope.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../models/subject.dart';
import 'level_screen.dart';
import 'profile_style_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final profile = state.profile!;
    final text = Theme.of(context).textTheme;

    return Scaffold(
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
                                  child: Text(profile.avatar, style: const TextStyle(fontSize: 36)),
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
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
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
    );
  }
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
