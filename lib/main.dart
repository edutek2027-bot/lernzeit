import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/app_services.dart';
import 'core/app_state.dart';
import 'widgets/start_splash.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  // The web page shows its own animated start screen (web/index.html).
  if (kIsWeb) {
    final (state, services) = await _start();
    runApp(LernzeitApp(state: state, services: services));
    return;
  }
  runApp(const SplashBoot(start: _start));
}

Future<(AppState, AppServices)> _start() async {
  final prefs = await SharedPreferences.getInstance();
  final state = await AppState.load(prefs);
  final services = await AppServices.create(state);
  return (state, services);
}

/// iOS / Android: shows the animated [StartSplash] while the app loads,
/// then fades into the app (at least one full splash animation).
class SplashBoot extends StatefulWidget {
  const SplashBoot({super.key, required this.start});

  final Future<(AppState, AppServices)> Function() start;

  @override
  State<SplashBoot> createState() => _SplashBootState();
}

class _SplashBootState extends State<SplashBoot> {
  (AppState, AppServices)? _ready;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final results = await Future.wait<Object?>([
      widget.start(),
      Future<void>.delayed(const Duration(milliseconds: 2700)),
    ]);
    if (!mounted) return;
    setState(() => _ready = results.first! as (AppState, AppServices));
  }

  @override
  Widget build(BuildContext context) {
    final ready = _ready;
    return MediaQuery.fromView(
      view: View.of(context),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: ready == null
              ? const StartSplash(key: Key('startSplash'))
              : LernzeitApp(key: const Key('app'), state: ready.$1, services: ready.$2),
        ),
      ),
    );
  }
}
