import 'package:material_ui/material_ui.dart';

import '../core/app_scope.dart';

/// Lets the user switch between Turkish, German and English.
class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key});

  static const _labels = {'tr': '🇹🇷 Türkçe', 'de': '🇩🇪 Deutsch', 'en': '🇬🇧 English'};

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final current = state.language ?? Localizations.localeOf(context).languageCode;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        for (final entry in _labels.entries)
          ChoiceChip(
            label: Text(entry.value, style: const TextStyle(fontSize: 16)),
            selected: current == entry.key,
            onSelected: (_) => state.setLanguage(entry.key),
          ),
      ],
    );
  }
}
