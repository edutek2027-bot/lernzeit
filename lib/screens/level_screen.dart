import 'package:material_ui/material_ui.dart';

import '../core/app_scope.dart';
import '../l10n/app_localizations.dart';
import '../models/story.dart';
import '../models/subject.dart';
import '../widgets/star_row.dart';
import 'quiz_screen.dart';
import 'curriculum/course_list_screen.dart';
import 'stories/story_library_screen.dart';
import 'letters/letter_screens.dart';

class LevelScreen extends StatelessWidget {
  const LevelScreen({super.key, required this.subject, this.homeActions});

  final Subject subject;

  /// Shown in the app bar when this screen is the child's home page.
  final List<Widget>? homeActions;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.of(context);
    // Religious Education also holds the prophet stories (Peygamber kıssaları).
    final extras = <Widget>[
      // Learning to read: letter by letter (Volksschule 1).
      if (subject == Subject.german)
        _ShelfCard(
          key: const Key('letterJourneyButton'),
          emoji: '🔤',
          title: l.letterJourney,
          subtitle: l.letterJourneySubtitle,
          color: subject.color,
          onTap: () =>
              Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => const LetterMapScreen())),
        ),
      if (subject == Subject.religion)
        _ShelfCard(
          key: const Key('prophetStoriesButton'),
          emoji: '🌙',
          title: l.prophetStoriesTitle,
          subtitle: l.prophetStoriesSubtitle,
          color: subject.color,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => StoryLibraryScreen(
                category: Story.prophetsCategory,
                title: l.prophetStoriesTitle,
                emoji: '🌙',
              ),
            ),
          ),
        ),
      if (subject == Subject.religion)
        _ShelfCard(
          key: const Key('weeklyReligionButton'),
          emoji: '🏫',
          title: l.schoolTitle,
          subtitle: l.schoolSubtitle,
          color: const Color(0xFF3FA796),
          icon: Icons.calendar_month_rounded,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const CourseListScreen(subject: 'religion')),
          ),
        ),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${subject.emoji}  ${subject.title(l)}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: homeActions,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: extras.length + subject.levelCount,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                if (i < extras.length) return extras[i];
                final level = i - extras.length + 1;
                final unlocked = state.isUnlocked(subject, level);
                return Opacity(
                  opacity: unlocked ? 1 : 0.55,
                  child: Card(
                    child: InkWell(
                      key: Key('level_$level'),
                      borderRadius: BorderRadius.circular(24),
                      onTap: () {
                        if (!unlocked) {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(SnackBar(content: Text(l.lockedHint)));
                          return;
                        }
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => QuizScreen(subject: subject, level: level),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: subject.color,
                              child: unlocked
                                  ? Text(
                                      '$level',
                                      style: const TextStyle(
                                        fontSize: 24,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    )
                                  : const Icon(Icons.lock_rounded, color: Colors.white),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l.levelNumber(level),
                                    style: Theme.of(context).textTheme.labelLarge,
                                  ),
                                  Text(
                                    subject.levelTitle(l, level),
                                    style: Theme.of(context).textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                            StarRow(filled: state.starsFor(subject, level)),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// A coloured entry card at the top of a subject (e.g. prophet stories).
class _ShelfCard extends StatelessWidget {
  const _ShelfCard({
    super.key,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    this.icon = Icons.headphones_rounded,
  });

  final IconData icon;
  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 40)),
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
                    Text(subtitle, style: const TextStyle(color: Colors.white, fontSize: 15)),
                  ],
                ),
              ),
              Icon(icon, color: Colors.white, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}
