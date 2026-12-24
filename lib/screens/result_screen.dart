import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/badge.dart';
import '../models/subject.dart';
import '../widgets/star_row.dart';
import 'quiz_screen.dart';
import '../widgets/mascot.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.subject,
    required this.level,
    required this.correct,
    required this.total,
    required this.stars,
    this.newBadges = const [],
  });

  final Subject subject;
  final int level;
  final int correct;
  final int total;
  final int stars;

  /// Badges earned with this round, shown below the score.
  final List<BadgeDefinition> newBadges;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final title = switch (stars) {
      3 => l.resultGreat,
      >= 1 => l.resultGood,
      _ => l.resultTryAgain,
    };
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.3, end: 1),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.elasticOut,
                  builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
                  child: Center(
                    child: Mascot(
                      key: const Key('mascot'),
                      size: 130,
                      mood: Mascot.forStars(stars),
                    ),
                  ),
                ),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: text.displaySmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Center(child: StarRow(filled: stars, size: 56)),
                for (final b in newBadges)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Card(
                      key: Key('resultBadge_${b.id}'),
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      child: ListTile(
                        leading: Text(b.emoji, style: const TextStyle(fontSize: 36)),
                        title: Text(
                          l.badgeNew,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          b.title.resolve(Localizations.localeOf(context).languageCode),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  l.resultScore(correct, total),
                  textAlign: TextAlign.center,
                  style: text.titleLarge,
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  key: const Key('playAgainButton'),
                  icon: const Icon(Icons.replay_rounded),
                  label: Text(l.playAgain),
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => QuizScreen(subject: subject, level: level),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const Key('backToLevelsButton'),
                  icon: const Icon(Icons.grid_view_rounded),
                  label: Text(l.backToLevels),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
