import 'package:material_ui/material_ui.dart';

import '../../core/app_scope.dart';
import '../../l10n/app_localizations.dart';
import '../../models/badge.dart';
import '../../services/badge_service.dart';

/// "My badges": earned badges in colour, the rest greyed out with progress.
class BadgesScreen extends StatefulWidget {
  const BadgesScreen({super.key});

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen> {
  late final Future<(Map<String, DateTime>, BadgeStats)> _data = () async {
    final badges = AppScope.servicesOf(context).badges;
    // Award anything earned in the meantime before showing the list.
    await badges.evaluate();
    return (await badges.earned(), await badges.stats());
  }();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('🏅  ${l.badgesTitle}')),
      body: SafeArea(
        child: FutureBuilder(
          future: _data,
          builder: (context, snapshot) {
            final data = snapshot.data;
            if (data == null) return const Center(child: CircularProgressIndicator());
            final (earned, stats) = data;
            return GridView.extent(
              padding: const EdgeInsets.all(16),
              maxCrossAxisExtent: 200,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.72,
              children: [
                for (final b in badgeDefinitions)
                  _BadgeTile(
                    key: Key('badge_${b.id}'),
                    badge: b,
                    earned: earned.containsKey(b.id),
                    value: stats.valueFor(b.rule),
                    language: lang,
                    lockedLabel: l.badgeLocked,
                    progressLabel: l.badgeProgress(
                      stats.valueFor(b.rule).clamp(0, b.threshold),
                      b.threshold,
                    ),
                    scheme: scheme,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({
    super.key,
    required this.badge,
    required this.earned,
    required this.value,
    required this.language,
    required this.lockedLabel,
    required this.progressLabel,
    required this.scheme,
  });

  final BadgeDefinition badge;
  final bool earned;
  final int value;
  final String language;
  final String lockedLabel;
  final String progressLabel;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      label: '${badge.title.resolve(language)}. ${earned ? '' : lockedLabel}',
      child: Card(
        color: earned ? scheme.secondaryContainer : scheme.surface,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Opacity(
                opacity: earned ? 1 : 0.3,
                child: ColorFiltered(
                  // Locked badges are shown in grey.
                  colorFilter: earned
                      ? const ColorFilter.mode(Colors.transparent, BlendMode.dst)
                      : const ColorFilter.matrix([
                          0.33, 0.33, 0.33, 0, 0, //
                          0.33, 0.33, 0.33, 0, 0,
                          0.33, 0.33, 0.33, 0, 0,
                          0, 0, 0, 1, 0,
                        ]),
                  child: Text(badge.emoji, style: const TextStyle(fontSize: 52)),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                badge.title.resolve(language),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Flexible(
                child: Text(
                  badge.description.resolve(language),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.fade,
                  style: text.bodySmall,
                ),
              ),
              if (!earned) ...[
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: (value / badge.threshold).clamp(0.0, 1.0),
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 2),
                Text(progressLabel, style: text.labelSmall),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
