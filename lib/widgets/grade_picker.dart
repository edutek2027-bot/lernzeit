import 'package:material_ui/material_ui.dart';

import '../core/app_scope.dart';
import '../l10n/app_localizations.dart';
import '../models/school_grade.dart';

/// Lets the child or a parent choose the school grade: Volksschule 1–4 and
/// Mittelschule 1–4. Saving the grade also sets the primary/secondary stage.
class GradePicker extends StatelessWidget {
  const GradePicker({super.key, this.onChanged});

  /// Called after the grade was saved.
  final ValueChanged<SchoolGrade>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final profile = state.profile;
    final current = profile?.grade;
    final text = Theme.of(context).textTheme;

    Widget group(String title, Iterable<SchoolGrade> grades) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final g in grades)
              ChoiceChip(
                key: Key('grade_${g.name}'),
                label: Text(g.code, style: const TextStyle(fontWeight: FontWeight.w700)),
                tooltip: g.label.resolve(Localizations.localeOf(context).languageCode),
                selected: g == current,
                onSelected: profile == null
                    ? null
                    : (_) async {
                        await state.saveProfile(profile.copyWith(grade: g));
                        onChanged?.call(g);
                      },
              ),
          ],
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        group(l.gradeVolksschule, SchoolGrade.values.where((g) => g.isVolksschule)),
        const SizedBox(height: 12),
        group(l.gradeMittelschule, SchoolGrade.values.where((g) => !g.isVolksschule)),
      ],
    );
  }
}
