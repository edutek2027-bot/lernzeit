import 'package:material_ui/material_ui.dart';

import '../core/app_scope.dart';
import '../l10n/app_localizations.dart';

/// DE / TR / EN switch for curriculum texts. German is the language of the
/// lesson in Austria; the others are translations where the founder added
/// them (missing translations show the German text).
class CurriculumLanguageChips extends StatelessWidget {
  const CurriculumLanguageChips({super.key});

  static const labels = {'de': '🇦🇹 DE', 'tr': '🇹🇷 TR', 'en': '🇬🇧 EN'};

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.of(context);
    return Semantics(
      label: l.textLanguage,
      child: Wrap(
        spacing: 6,
        children: [
          for (final e in labels.entries)
            ChoiceChip(
              key: Key('curriculumLang_${e.key}'),
              label: Text(e.value),
              visualDensity: VisualDensity.compact,
              selected: state.curriculumLanguage == e.key,
              onSelected: (_) => state.setCurriculumLanguage(e.key),
            ),
        ],
      ),
    );
  }
}
