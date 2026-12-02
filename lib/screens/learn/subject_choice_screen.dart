import 'package:material_ui/material_ui.dart';

import '../../core/app_scope.dart';
import '../../l10n/app_localizations.dart';
import '../../models/subject.dart';
import '../../widgets/playful.dart';

/// "Was möchtest du lernen?" – chosen once, changeable later. Religion is
/// the recommended first choice; the screen stays calm and simple.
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

    Future<void> choose(Subject s) async {
      await state.setSubject(s.name);
      if (canClose && context.mounted) Navigator.of(context).pop();
    }

    return Scaffold(
      appBar: canClose ? AppBar() : null,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              children: [
                PopIn(
                  child: Text(
                    l.chooseSubjectTitle,
                    textAlign: TextAlign.center,
                    style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 28),
                PopIn(
                  delay: const Duration(milliseconds: 120),
                  child: _BigChoice(
                    subject: Subject.religion,
                    onTap: () => choose(Subject.religion),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    for (final (i, s) in order.skip(1).indexed) ...[
                      if (i > 0) const SizedBox(width: 12),
                      Expanded(
                        child: PopIn(
                          delay: Duration(milliseconds: 240 + 80 * i),
                          child: _SmallChoice(subject: s, onTap: () => choose(s)),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 24),
                Text(l.chooseLaterHint, textAlign: TextAlign.center, style: text.bodyMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BigChoice extends StatelessWidget {
  const _BigChoice({required this.subject, required this.onTap});

  final Subject subject;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Squishy(
      key: Key('chooseSubject_${subject.name}'),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        decoration: BoxDecoration(
          color: subject.color,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: subject.color.withValues(alpha: 0.35),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            Bobbing(child: Text(subject.emoji, style: const TextStyle(fontSize: 72))),
            const SizedBox(height: 8),
            Text(
              subject.title(l),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '⭐ ${l.recommended}',
                style: TextStyle(color: subject.color, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallChoice extends StatelessWidget {
  const _SmallChoice({required this.subject, required this.onTap});

  final Subject subject;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Squishy(
      key: Key('chooseSubject_${subject.name}'),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: subject.color.withValues(alpha: 0.5), width: 2),
        ),
        child: Column(
          children: [
            Text(subject.emoji, style: const TextStyle(fontSize: 34)),
            const SizedBox(height: 4),
            Text(
              subject.title(l),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
