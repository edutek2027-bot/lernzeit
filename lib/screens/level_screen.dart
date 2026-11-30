import 'package:material_ui/material_ui.dart';

import '../core/app_scope.dart';
import '../l10n/app_localizations.dart';
import '../models/subject.dart';
import '../widgets/star_row.dart';
import 'quiz_screen.dart';

class LevelScreen extends StatelessWidget {
  const LevelScreen({super.key, required this.subject});

  final Subject subject;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${subject.emoji}  ${subject.title(l)}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: subject.levelCount,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final level = i + 1;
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
