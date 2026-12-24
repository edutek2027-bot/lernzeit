import 'package:material_ui/material_ui.dart';

import '../core/app_scope.dart';
import '../l10n/app_localizations.dart';
import '../models/profile.dart';
import '../widgets/language_picker.dart';
import '../widgets/mascot.dart';

/// First-run screen: name, avatar and language. No e-mail, no account.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _name = TextEditingController();
  String _avatar = Profile.avatars.first;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final state = AppScope.read(context);
    // Persist the language that is currently shown so it stays stable.
    if (state.language == null) {
      await state.setLanguage(Localizations.localeOf(context).languageCode);
    }
    await state.saveProfile(Profile(name: name, avatar: _avatar));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                // The form is compact enough to fit a phone screen; it only
                // scrolls on very small screens or while the keyboard is open.
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    children: [
                      Row(
                        children: [
                          const Mascot(key: Key('mascot'), size: 84),
                          const SizedBox(width: 6),
                          Expanded(child: SpeechBubble(child: Text(l.mascotHi))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l.welcomeTitle,
                        textAlign: TextAlign.center,
                        style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(l.welcomeSubtitle, textAlign: TextAlign.center, style: text.titleSmall),
                      const SizedBox(height: 16),
                      Text(l.whatIsYourName, style: text.titleMedium),
                      const SizedBox(height: 6),
                      TextField(
                        key: const Key('nameField'),
                        controller: _name,
                        maxLength: Profile.maxNameLength,
                        textCapitalization: TextCapitalization.words,
                        autocorrect: false,
                        enableSuggestions: false,
                        style: const TextStyle(fontSize: 20),
                        decoration: InputDecoration(
                          hintText: l.nameHint,
                          counterText: '',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        ),
                        onSubmitted: (_) => _start(),
                      ),
                      const SizedBox(height: 14),
                      Text(l.chooseAvatar, style: text.titleMedium),
                      const SizedBox(height: 6),
                      // Five buddies per row on every phone width.
                      LayoutBuilder(
                        builder: (context, box) {
                          final size = ((box.maxWidth - 4 * 8) / 5).clamp(40.0, 56.0);
                          return Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              for (final a in Profile.avatars)
                                Semantics(
                                  button: true,
                                  selected: a == _avatar,
                                  child: InkWell(
                                    key: Key('avatar_$a'),
                                    borderRadius: BorderRadius.circular(32),
                                    onTap: () => setState(() => _avatar = a),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      width: size,
                                      height: size,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.surface,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: a == _avatar ? primary : Colors.transparent,
                                          width: 3,
                                        ),
                                      ),
                                      child: Text(a, style: TextStyle(fontSize: size * 0.54)),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      Text(l.language, style: text.titleMedium),
                      const SizedBox(height: 6),
                      const LanguagePicker(),
                    ],
                  ),
                ),
                // Always visible: the start button never needs scrolling.
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const Key('startButton'),
                      onPressed: _name.text.trim().isEmpty ? null : _start,
                      child: Text(l.startButton),
                    ),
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
