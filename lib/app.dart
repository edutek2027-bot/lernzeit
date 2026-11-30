import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'core/app_scope.dart';
import 'core/app_state.dart';
import 'core/theme.dart';
import 'l10n/app_localizations.dart';
import 'screens/break_screen.dart';
import 'screens/home_screen.dart';
import 'screens/parent_area_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/speech_service.dart';

final _navigatorKey = GlobalKey<NavigatorState>();

/// Opens the PIN-protected parent area from anywhere, including the break
/// overlay that sits above the navigator.
Future<void> openParentArea(AppState state) async {
  final navigator = _navigatorKey.currentState;
  if (navigator == null || state.parentSessionActive) return;
  state.parentSessionActive = true;
  try {
    await navigator.push(MaterialPageRoute<void>(builder: (_) => const ParentAreaScreen()));
  } finally {
    state.parentSessionActive = false;
  }
}

class LernzeitApp extends StatefulWidget {
  const LernzeitApp({super.key, required this.state, required this.speech});

  final AppState state;
  final SpeechService speech;

  @override
  State<LernzeitApp> createState() => _LernzeitAppState();
}

class _LernzeitAppState extends State<LernzeitApp> with WidgetsBindingObserver {
  static const _tick = Duration(seconds: 15);
  Timer? _usageTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startUsageTimer();
  }

  /// Counts screen time only while the app is in the foreground.
  void _startUsageTimer() {
    _usageTimer?.cancel();
    _usageTimer = Timer.periodic(_tick, (_) {
      if (widget.state.hasProfile) widget.state.addUsage(_tick.inSeconds);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    if (lifecycle == AppLifecycleState.resumed) {
      _startUsageTimer();
    } else {
      _usageTimer?.cancel();
      widget.speech.stop();
    }
  }

  @override
  void dispose() {
    _usageTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: widget.state,
      speech: widget.speech,
      child: ListenableBuilder(
        listenable: widget.state,
        builder: (context, _) {
          final lang = widget.state.language;
          return MaterialApp(
            navigatorKey: _navigatorKey,
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            debugShowCheckedModeBanner: false,
            theme: LernzeitTheme.light(),
            locale: lang == null ? null : Locale(lang),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            localeResolutionCallback: (device, supported) {
              for (final l in supported) {
                if (l.languageCode == device?.languageCode) return l;
              }
              return const Locale('en');
            },
            home: const _Root(),
            builder: (context, child) => Stack(
              children: [
                ?child,
                if (widget.state.showBreak)
                  Positioned.fill(
                    child: BreakScreen(onParentArea: () => openParentArea(widget.state)),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return state.hasProfile ? const HomeScreen() : const WelcomeScreen();
  }
}
