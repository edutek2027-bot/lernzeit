import 'package:material_ui/material_ui.dart';

import '../core/app_scope.dart';
import '../l10n/app_localizations.dart';
import '../models/profile.dart';
import '../models/user_style.dart';
import '../widgets/curriculum_language_chips.dart';

/// "My profile": the child personalises name, avatar, colour theme,
/// light/dark mode, font and text size. Every change is applied and saved
/// immediately, so the child sees the result right away.
class ProfileStyleScreen extends StatefulWidget {
  const ProfileStyleScreen({super.key});

  @override
  State<ProfileStyleScreen> createState() => _ProfileStyleScreenState();
}

class _ProfileStyleScreenState extends State<ProfileStyleScreen> {
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: AppScope.read(context).profile?.name ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Saves the name when it is valid; an empty field keeps the old name.
  void _saveName(String value) {
    final state = AppScope.read(context);
    final profile = state.profile;
    final name = value.trim();
    if (profile == null || name.isEmpty || name == profile.name) return;
    state.saveProfile(profile.copyWith(name: name));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final style = state.style;
    final profile = state.profile;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    void setStyle(UserStyle s) => state.setStyle(s);

    Widget section(String title, Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.myProfile)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                if (profile != null) ...[
                  Center(
                    child: CircleAvatar(
                      radius: 44,
                      backgroundColor: scheme.surface,
                      child: Text(profile.avatar, style: const TextStyle(fontSize: 52)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  section(
                    l.whatIsYourName,
                    TextField(
                      key: const Key('profileNameField'),
                      controller: _name,
                      maxLength: Profile.maxNameLength,
                      textCapitalization: TextCapitalization.words,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: const InputDecoration(counterText: '', isDense: true),
                      onChanged: _saveName,
                      onSubmitted: _saveName,
                    ),
                  ),
                  section(
                    l.chooseAvatar,
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final a in Profile.avatars)
                          _ChoiceCircle(
                            key: Key('styleAvatar_$a'),
                            selected: a == profile.avatar,
                            onTap: () => state.saveProfile(profile.copyWith(avatar: a)),
                            child: Text(a, style: const TextStyle(fontSize: 28)),
                          ),
                      ],
                    ),
                  ),
                ],
                section(
                  l.styleTheme,
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final p in ThemePalette.values)
                        _PaletteTile(
                          key: Key('palette_${p.name}'),
                          palette: p,
                          label: p.label(l),
                          selected: p == style.palette,
                          onTap: () => setStyle(style.copyWith(palette: p)),
                        ),
                    ],
                  ),
                ),
                section(
                  l.appearance,
                  SegmentedButton<AppearanceMode>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: AppearanceMode.light,
                        icon: const Icon(Icons.light_mode_rounded),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(AppearanceMode.light.label(l), maxLines: 1),
                        ),
                      ),
                      ButtonSegment(
                        value: AppearanceMode.dark,
                        icon: const Icon(Icons.dark_mode_rounded),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(AppearanceMode.dark.label(l), maxLines: 1),
                        ),
                      ),
                      ButtonSegment(
                        value: AppearanceMode.system,
                        icon: const Icon(Icons.brightness_auto_rounded),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(AppearanceMode.system.label(l), maxLines: 1),
                        ),
                      ),
                    ],
                    selected: {style.appearance},
                    onSelectionChanged: (s) => setStyle(style.copyWith(appearance: s.first)),
                  ),
                ),
                section(
                  l.fontTitle,
                  Column(
                    children: [
                      for (final f in AppFont.values)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _FontTile(
                            key: Key('font_${f.name}'),
                            font: f,
                            label: f.label(l),
                            sample: l.fontSample,
                            selected: f == style.font,
                            onTap: () => setStyle(style.copyWith(font: f)),
                          ),
                        ),
                    ],
                  ),
                ),
                section(
                  l.soundTitle,
                  Card(
                    margin: EdgeInsets.zero,
                    child: Column(
                      children: [
                        SwitchListTile(
                          key: const Key('soundMusic'),
                          secondary: const Icon(Icons.music_note_rounded),
                          title: Text(l.musicSetting),
                          value: state.sound.music,
                          onChanged: (v) => state.setSound(state.sound.copyWith(music: v)),
                        ),
                        SwitchListTile(
                          key: const Key('soundEffects'),
                          secondary: const Icon(Icons.celebration_rounded),
                          title: Text(l.effectsSetting),
                          value: state.sound.effects,
                          onChanged: (v) => state.setSound(state.sound.copyWith(effects: v)),
                        ),
                        SwitchListTile(
                          key: const Key('soundReadAloud'),
                          secondary: const Icon(Icons.record_voice_over_rounded),
                          title: Text(l.readAloud),
                          value: state.sound.readAloud,
                          onChanged: (v) => state.setSound(state.sound.copyWith(readAloud: v)),
                        ),
                      ],
                    ),
                  ),
                ),
                // Language of the lesson texts (German is the language of
                // the lesson; TR/EN are translations where available).
                section(l.textLanguage, const CurriculumLanguageChips()),
                section(
                  l.textSize,
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final t in TextSizeOption.values)
                        ChoiceChip(
                          key: Key('textSize_${t.name}'),
                          avatar: Text('A', style: TextStyle(fontSize: 12 * t.factor + 2)),
                          label: Text(t.label(l)),
                          showCheckmark: false,
                          selected: t == style.textSize,
                          onSelected: (_) => setStyle(style.copyWith(textSize: t)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A round, selectable tile (used for avatars).
class _ChoiceCircle extends StatelessWidget {
  const _ChoiceCircle({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 54,
          height: 54,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.surface,
            shape: BoxShape.circle,
            border: Border.all(color: selected ? scheme.primary : Colors.transparent, width: 3),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Shows a palette as a mini preview: background, primary and accent swatches.
class _PaletteTile extends StatelessWidget {
  const _PaletteTile({
    super.key,
    required this.palette,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final ThemePalette palette;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final preview = ColorScheme.fromSeed(seedColor: palette.seed, brightness: brightness);
    final background = brightness == Brightness.dark
        ? palette.darkBackground
        : palette.lightBackground;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 96,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 3 : 1,
            ),
          ),
          child: Column(
            children: [
              Text(palette.emoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final c in [preview.primary, preview.tertiary, preview.secondaryContainer])
                    Container(
                      width: 16,
                      height: 16,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: preview.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A font option rendered in its own font so the child can compare.
class _FontTile extends StatelessWidget {
  const _FontTile({
    super.key,
    required this.font,
    required this.label,
    required this.sample,
    required this.selected,
    required this.onTap,
  });

  final AppFont font;
  final String label;
  final String sample;
  final bool selected;
  final VoidCallback onTap;

  /// The font family to preview. The standard option must show the
  /// platform default, not the font currently set on the theme.
  String? _previewFamily(BuildContext context) =>
      font.fontFamily ??
      Typography.material2021(platform: Theme.of(context).platform).black.bodyMedium?.fontFamily;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 3 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontFamily: _previewFamily(context),
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sample,
                      style: TextStyle(fontFamily: _previewFamily(context), fontSize: 15),
                    ),
                  ],
                ),
              ),
              if (selected) Icon(Icons.check_circle_rounded, color: scheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
