import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'core/app_scope.dart';
import 'core/app_services.dart';
import 'core/app_state.dart';
import 'core/theme.dart';
import 'l10n/app_localizations.dart';
import 'models/profile.dart';
import 'screens/break_screen.dart';
import 'models/subject.dart';
import 'screens/home_screen.dart';
import 'screens/learn/religion_home.dart';
import 'screens/learn/subject_choice_screen.dart';
import 'screens/level_screen.dart';
import 'screens/intro_screen.dart';
import 'screens/parent_area_screen.dart';
import 'screens/welcome_screen.dart';

final _navigatorKey = GlobalKey<NavigatorState>();

/// Lets screens know when they are covered or revealed (used to play
/// background music only on the home screen).
final routeObserver = RouteObserver<ModalRoute<void>>();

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
  const LernzeitApp({super.key, required this.state, required this.services});

  final AppState state;
  final AppServices services;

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
    widget.state.addListener(_onStateChanged);
    _startUsageTimer();
    // Look for new content in the background once the app is up.
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.services.contentSync.syncIfDue());
  }

  /// Sound settings may have changed: start or stop background music.
  void _onStateChanged() => widget.services.audio.refresh();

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
      widget.services.audio.resume();
      widget.services.contentSync.syncIfDue();
    } else {
      _usageTimer?.cancel();
      widget.services.speech.stop();
      widget.services.audio.suspend();
    }
  }

  @override
  void dispose() {
    _usageTimer?.cancel();
    widget.state.removeListener(_onStateChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: widget.state,
      services: widget.services,
      child: ListenableBuilder(
        listenable: widget.state,
        builder: (context, _) {
          final lang = widget.state.language;
          final style = widget.state.style;
          final level = widget.state.profile?.level ?? AgeLevel.primary;
          ThemeData theme(Brightness b) => LernzeitTheme.build(
            palette: style.palette,
            brightness: b,
            font: style.font,
            level: level,
          );
          return MaterialApp(
            navigatorKey: _navigatorKey,
            navigatorObservers: [routeObserver],
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            debugShowCheckedModeBanner: false,
            theme: theme(Brightness.light),
            darkTheme: theme(Brightness.dark),
            themeMode: style.appearance.themeMode,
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
            builder: (context, child) {
              // The child's text size multiplies the device accessibility
              // setting; capped so layouts stay usable.
              final media = MediaQuery.of(context);
              final scale = (media.textScaler.scale(1) * style.textSize.factor).clamp(0.8, 1.6);
              return _TabletZoom(
                media: media.copyWith(textScaler: TextScaler.linear(scale)),
                child: Listener(
                  onPointerDown: (_) => widget.services.audio.userInteracted(),
                  child: Stack(
                    children: [
                      ?child,
                      if (widget.state.showBreak)
                        Positioned.fill(
                          child: BreakScreen(onParentArea: () => openParentArea(widget.state)),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// First screen: the animated intro once per app start, then the welcome
/// form (first run) or the home screen.
class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  bool _introDone = false;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final Widget next = !state.hasProfile
        ? const WelcomeScreen()
        : switch (state.subject) {
            null => const SubjectChoiceScreen(),
            'religion' => const ReligionHome(),
            'all' => const HomeScreen(),
            final name => _SubjectHome(
              subject: Subject.values.firstWhere((s) => s.name == name, orElse: () => Subject.math),
            ),
          };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: _introDone ? next : IntroScreen(onDone: () => setState(() => _introDone = true)),
    );
  }
}

/// Home page for a subject other than Religion: its levels, with the same
/// quiet header actions (change subject, parent area).
class _SubjectHome extends StatelessWidget {
  const _SubjectHome({required this.subject});

  final Subject subject;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = AppScope.of(context);
    return HomeMusic(
      child: LevelScreen(
        subject: subject,
        homeActions: [
          IconButton(
            key: const Key('changeSubjectButton'),
            tooltip: l.changeSubject,
            icon: const Icon(Icons.swap_horiz_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SubjectChoiceScreen(canClose: true)),
            ),
          ),
          IconButton(
            key: const Key('parentButton'),
            tooltip: l.parentArea,
            icon: const Icon(Icons.lock_outline_rounded),
            onPressed: () => openParentArea(state),
          ),
        ],
      ),
    );
  }
}

/// Tablets get the same layout, only bigger: the app is laid out for a
/// smaller screen and scaled up, so pictures, letters and buttons grow
/// together (about 1.3× on a 10-inch tablet). Phones are not scaled.
class _TabletZoom extends StatelessWidget {
  const _TabletZoom({required this.media, required this.child});

  final MediaQueryData media;
  final Widget child;

  static double zoomFor(Size size) => (size.shortestSide / 640).clamp(1.0, 1.4);

  @override
  Widget build(BuildContext context) {
    final zoom = zoomFor(media.size);
    if (zoom == 1.0) return MediaQuery(data: media, child: child);
    final size = media.size / zoom;
    return FittedBox(
      fit: BoxFit.fill,
      child: SizedBox.fromSize(
        size: size,
        child: MediaQuery(
          data: media.copyWith(
            size: size,
            padding: media.padding / zoom,
            viewPadding: media.viewPadding / zoom,
            viewInsets: media.viewInsets / zoom,
          ),
          child: child,
        ),
      ),
    );
  }
}
