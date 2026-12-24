import 'package:material_ui/material_ui.dart';

import '../../core/app_scope.dart';
import '../../l10n/app_localizations.dart';
import '../../models/subject.dart';
import '../../widgets/mascot.dart';
import '../../widgets/playful.dart';

/// "Was möchtest du lernen?" – chosen once, changeable later. The learning
/// panda greets the child; the four subjects are equal cards in a grid,
/// Religionsunterricht first.
class SubjectChoiceScreen extends StatelessWidget {
  const SubjectChoiceScreen({super.key, this.canClose = false});

  /// True when opened from a home screen (shows a close button).
  final bool canClose;

  static const order = [Subject.religion, Subject.math, Subject.german, Subject.english];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    final name = state.profile?.name.trim() ?? '';

    Future<void> choose(Subject s) async {
      await state.setSubject(s.name);
      if (canClose && context.mounted) Navigator.of(context).pop();
    }

    return Scaffold(
      appBar: canClose ? AppBar() : null,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              children: [
                PopIn(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Mascot(key: Key('mascot'), size: 104),
                      const SizedBox(width: 6),
                      Expanded(
                        child: SpeechBubble(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name.isEmpty ? l.mascotHi : l.mascotHello(name),
                                style: text.bodyLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l.chooseSubjectTitle,
                                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.82,
                  children: [
                    for (final (i, s) in order.indexed)
                      PopIn(
                        delay: Duration(milliseconds: 120 + 90 * i),
                        child: _SubjectCard(subject: s, index: i, onTap: () => choose(s)),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(l.chooseLaterHint, textAlign: TextAlign.center, style: text.bodyMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One subject: a big picture in a white circle with two little floating
/// symbols, the name and what it is about. All four cards look alike.
class _SubjectCard extends StatelessWidget {
  const _SubjectCard({required this.subject, required this.index, required this.onTap});

  final Subject subject;
  final int index;
  final VoidCallback onTap;

  static const _decor = {
    Subject.religion: ('🌙', '⭐'),
    Subject.math: ('➕', '🔺'),
    Subject.german: ('✏️', '🔤'),
    Subject.english: ('💬', '🎵'),
  };

  String _hint(AppLocalizations l) => switch (subject) {
    Subject.religion => l.subjectHintReligion,
    Subject.math => l.subjectHintMath,
    Subject.german => l.subjectHintGerman,
    Subject.english => l.subjectHintEnglish,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = subject.color;
    final (a, b) = _decor[subject]!;
    return Squishy(
      key: Key('chooseSubject_${subject.name}'),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(c, Colors.white, 0.25)!, c],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(color: c.withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 8)),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
        child: Column(
          children: [
            // The picture takes the space the texts leave, so long names
            // or a large text size never overflow the card.
            Expanded(
              child: FittedBox(
                child: SizedBox(
                  width: 128,
                  height: 100,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Bobbing(
                          height: 3.0 + index,
                          child: Text(subject.emoji, style: const TextStyle(fontSize: 50)),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        top: 0,
                        child: Text(a, style: const TextStyle(fontSize: 22)),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 2,
                        child: Text(b, style: const TextStyle(fontSize: 22)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // One line, shrunk if needed ("Religionsunterricht"), so all
            // four cards keep the same picture size.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                subject.title(l),
                maxLines: 1,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(13) * 1.3 * 2,
              child: Text(
                _hint(l),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.92),
                  fontSize: 13,
                  height: 1.25,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
