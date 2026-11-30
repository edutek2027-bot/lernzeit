import 'package:material_ui/material_ui.dart';

import '../core/app_scope.dart';
import '../l10n/app_localizations.dart';
import '../models/badge.dart';

/// Checks for newly earned badges and celebrates them. Call after any
/// finished activity (story, memory game, quiz round).
Future<List<BadgeDefinition>> checkAndCelebrateBadges(BuildContext context) async {
  final badges = AppScope.servicesOf(context).badges;
  final fresh = await badges.evaluate();
  if (fresh.isNotEmpty && context.mounted) await showNewBadges(context, fresh);
  return fresh;
}

Future<void> showNewBadges(BuildContext context, List<BadgeDefinition> badges) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      final l = AppLocalizations.of(context);
      final lang = Localizations.localeOf(context).languageCode;
      return AlertDialog(
        key: const Key('newBadgesDialog'),
        title: Text('🎉 ${l.badgeNew}', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final b in badges)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.4, end: 1),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.elasticOut,
                      builder: (context, v, child) => Transform.scale(scale: v, child: child),
                      child: Text(b.emoji, style: const TextStyle(fontSize: 64)),
                    ),
                    Text(
                      b.title.resolve(lang),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(b.description.resolve(lang), textAlign: TextAlign.center),
                  ],
                ),
              ),
          ],
        ),
        actions: [FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.done))],
      );
    },
  );
}
