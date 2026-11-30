import 'package:material_ui/material_ui.dart';

import '../core/app_scope.dart';
import '../l10n/app_localizations.dart';
import '../models/profile.dart';
import '../widgets/language_picker.dart';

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
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Text('📚✨', textAlign: TextAlign.center, style: TextStyle(fontSize: 64)),
                Text(
                  l.welcomeTitle,
                  textAlign: TextAlign.center,
                  style: text.displaySmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(l.welcomeSubtitle, textAlign: TextAlign.center, style: text.titleMedium),
                const SizedBox(height: 28),
                Text(l.whatIsYourName, style: text.titleLarge),
                const SizedBox(height: 8),
                TextField(
                  key: const Key('nameField'),
                  controller: _name,
                  maxLength: Profile.maxNameLength,
                  textCapitalization: TextCapitalization.words,
                  autocorrect: false,
                  enableSuggestions: false,
                  style: const TextStyle(fontSize: 22),
                  decoration: InputDecoration(hintText: l.nameHint, counterText: ''),
                  onSubmitted: (_) => _start(),
                ),
                const SizedBox(height: 20),
                Text(l.chooseAvatar, style: text.titleLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final a in Profile.avatars)
                      Semantics(
                        button: true,
                        selected: a == _avatar,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(40),
                          onTap: () => setState(() => _avatar = a),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 68,
                            height: 68,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: a == _avatar
                                    ? Theme.of(context).colorScheme.primary
                                    : Colors.transparent,
                                width: 4,
                              ),
                            ),
                            child: Text(a, style: const TextStyle(fontSize: 36)),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(l.language, style: text.titleLarge),
                const SizedBox(height: 8),
                const LanguagePicker(),
                const SizedBox(height: 32),
                FilledButton(
                  key: const Key('startButton'),
                  onPressed: _name.text.trim().isEmpty ? null : _start,
                  child: Text(l.startButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
