import 'package:material_ui/material_ui.dart';

import '../services/speech_service.dart';
import 'app_state.dart';

/// Makes [AppState] and services available to the widget tree and rebuilds
/// dependents when the state changes.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required this.speech, required super.child})
    : super(notifier: state);

  final SpeechService speech;

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Access without subscribing to rebuilds (for callbacks).
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static SpeechService speechOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.speech;
}
