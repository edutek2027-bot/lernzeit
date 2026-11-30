import 'package:material_ui/material_ui.dart';

import '../core/app_scope.dart';
import '../core/app_state.dart';
import '../l10n/app_localizations.dart';
import '../models/profile.dart';
import '../models/subject.dart';
import '../widgets/content_update_panel.dart';
import '../widgets/language_picker.dart';

/// Overview and settings for parents.
class ParentDashboard extends StatelessWidget {
  const ParentDashboard({super.key, required this.onChangePin});

  final VoidCallback onChangePin;

  Future<bool> _confirm(BuildContext context, String message) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.confirm),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    final profile = state.profile;

    Widget section(String title, List<Widget> children) => Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l.dashboardTitle),
        leading: IconButton(
          tooltip: l.exitParentArea,
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (profile != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      children: [
                        Text(profile.avatar, style: const TextStyle(fontSize: 40)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            profile.name,
                            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        Text('⭐ ${state.totalStars}', style: text.titleLarge),
                      ],
                    ),
                  ),
                section(l.progressTitle, [
                  for (final s in Subject.values)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${s.emoji}  ${s.title(l)}',
                                  style: text.titleMedium,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(l.starsOfMax(state.subjectStars(s), s.maxStars)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: state.subjectStars(s) / s.maxStars,
                              minHeight: 10,
                              color: s.color,
                              backgroundColor: s.color.withValues(alpha: 0.15),
                            ),
                          ),
                        ],
                      ),
                    ),
                ]),
                section(l.storiesAndGames, [
                  FutureBuilder(
                    future: AppScope.servicesOf(context).badges.stats(),
                    builder: (context, snapshot) {
                      final stats = snapshot.data;
                      if (stats == null) return const SizedBox(height: 48);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '📖  ${l.storiesDone(stats.storiesCompleted)}',
                            style: text.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '🃏  ${l.memoryGamesDone(stats.memoryGames)}',
                            style: text.titleMedium,
                          ),
                        ],
                      );
                    },
                  ),
                ]),
                section(l.screenTime, [
                  Text(l.usedToday(state.usedMinutesToday), style: text.titleMedium),
                  const SizedBox(height: 12),
                  Text(l.dailyLimit),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final m in AppState.dailyLimitOptions)
                        ChoiceChip(
                          key: Key('limit_$m'),
                          label: Text(m == 0 ? l.unlimited : l.minutesShort(m)),
                          selected: state.dailyLimitMinutes == m,
                          onSelected: (_) => state.setDailyLimit(m),
                        ),
                    ],
                  ),
                ]),
                section(l.settings, [
                  if (profile != null) ...[
                    Text(l.ageLevel),
                    const SizedBox(height: 8),
                    // Primary/secondary switches theme density today and the
                    // content set once middle-school content is published.
                    SegmentedButton<AgeLevel>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(value: AgeLevel.primary, label: Text(l.ageLevelPrimary)),
                        ButtonSegment(value: AgeLevel.secondary, label: Text(l.ageLevelSecondary)),
                      ],
                      selected: {profile.level},
                      onSelectionChanged: (s) =>
                          state.saveProfile(profile.copyWith(level: s.first)),
                    ),
                    const SizedBox(height: 8),
                  ],
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.readAloud),
                    value: state.soundEnabled,
                    onChanged: state.setSoundEnabled,
                  ),
                  const SizedBox(height: 8),
                  Text(l.language),
                  const SizedBox(height: 8),
                  const LanguagePicker(),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.password_rounded),
                    label: Text(l.changePin),
                    onPressed: onChangePin,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.restart_alt_rounded),
                    label: Text(l.resetProgress),
                    onPressed: () async {
                      final services = AppScope.servicesOf(context);
                      if (await _confirm(context, l.resetProgressConfirm)) {
                        await state.resetProgress();
                        await services.progress.clear();
                        await services.badges.clear();
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                    icon: const Icon(Icons.delete_forever_rounded),
                    label: Text(l.deleteAllData),
                    onPressed: () async {
                      final navigator = Navigator.of(context);
                      final services = AppScope.servicesOf(context);
                      if (await _confirm(context, l.deleteAllDataConfirm)) {
                        await state.deleteAllData();
                        await services.progress.clear();
                        await services.badges.clear();
                        await services.media.clear();
                        navigator.popUntil((route) => route.isFirst);
                      }
                    },
                  ),
                ]),
                section(l.contentUpdateTitle, [const ContentUpdatePanel()]),
                section(l.privacyTitle, [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('🔒', style: TextStyle(fontSize: 28)),
                      const SizedBox(width: 12),
                      Expanded(child: Text(l.privacyNote, style: text.bodyLarge)),
                    ],
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
