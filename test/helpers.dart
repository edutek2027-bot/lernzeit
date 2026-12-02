import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lernzeit/app.dart';
import 'package:lernzeit/core/app_services.dart';
import 'package:lernzeit/core/app_state.dart';
import 'package:lernzeit/data/database.dart';
import 'package:lernzeit/services/audio_service.dart';
import 'package:lernzeit/services/media_file_store_io.dart';
import 'package:lernzeit/services/share_service.dart';
import 'package:lernzeit/services/speech_service.dart';
import 'package:lernzeit/services/story_player.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Opens a fresh database file in a temporary folder. The no-isolate FFI
/// factory runs synchronously, so it also works inside widget tests.
Future<(AppDatabase, Directory)> openTestDatabase() async {
  sqfliteFfiInit();
  final dir = await Directory.systemTemp.createTemp('lernzeit_test_');
  addTearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });
  final db = await AppDatabase.open(databaseFactoryFfiNoIsolate, '${dir.path}/test.db');
  addTearDown(db.close);
  return (db, dir);
}

/// Everything a widget test needs, with silent audio and fake network.
class TestApp {
  TestApp(this.state, this.services, this.speech, this.audio);

  final AppState state;
  final AppServices services;
  final SilentSpeechService speech;
  final SilentAudioService audio;

  RecordingShareService get sharing => services.sharing as RecordingShareService;

  static Future<TestApp> create({
    Map<String, Object> prefs = const {},
    http.Client? client,
    SilentSpeechService? speech,
    String? contentBaseUrl,
    DateTime Function()? clock,
  }) async {
    // Existing tests use the full overview; the new start (subject choice,
    // Religion home) is tested on its own with an explicit 'subject'.
    SharedPreferences.setMockInitialValues({
      if (prefs.containsKey('profile') && !prefs.containsKey('subject')) 'subject': 'all',
      ...prefs,
    });
    final state = await AppState.load(await SharedPreferences.getInstance(), clock: clock);
    final (db, dir) = await openTestDatabase();
    final silentSpeech = speech ?? SilentSpeechService();
    final audio = SilentAudioService(settings: () => state.sound);
    final services = AppServices.withStorage(
      state: state,
      database: db,
      store: IoMediaFileStore(Directory('${dir.path}/media')),
      speech: silentSpeech,
      audio: audio,
      // No network by default: content sync fails fast, without retries.
      client: client ?? MockClient((_) async => throw const SocketException('no network')),
      engines: (s, m) => VoiceOnlyStoryEngineFactory(speech: s, media: m),
      sharing: RecordingShareService(),
      contentBaseUrl: contentBaseUrl ?? 'https://cdn.example.org/content/',
    );
    return TestApp(state, services, silentSpeech, audio);
  }

  /// For widget tests: file and database setup must run in real time, not
  /// in the test's fake-async zone.
  static Future<TestApp> start(
    WidgetTester tester, {
    Map<String, Object> prefs = const {},
    http.Client? client,
    SilentSpeechService? speech,
    String? contentBaseUrl,
    DateTime Function()? clock,
  }) async {
    final app = await tester.runAsync(
      () => create(
        prefs: prefs,
        client: client,
        speech: speech,
        contentBaseUrl: contentBaseUrl,
        clock: clock,
      ),
    );
    return app!;
  }

  /// Pumps the app on a phone-sized screen.
  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(LernzeitApp(state: state, services: services));
    await tester.pumpAndSettle();
  }
}

/// Remembers what was shared and which links were opened.
class RecordingShareService extends ShareService {
  final List<String> shared = [];
  final List<Uri> opened = [];

  @override
  Future<bool> shareText(String text, {String? subject, Rect? origin}) async {
    shared.add(text);
    return true;
  }

  @override
  Future<bool> openLink(Uri uri) async {
    opened.add(uri);
    return uri.scheme == 'https';
  }
}
