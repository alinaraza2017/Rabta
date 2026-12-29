import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/services/local_store.dart';
import 'core/services/logger.dart';
import 'firebase_options.dart';

/// Sideloaded release APKs cannot pass Play Integrity. Build those with
/// `--dart-define=APP_CHECK_DEBUG=true` and register the printed debug token.
const _appCheckDebug = bool.fromEnvironment(
  'APP_CHECK_DEBUG',
  defaultValue: kDebugMode,
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kReleaseMode) Logger.level = Level.warning;
  _installErrorHandlers();
  GoogleFonts.config.allowRuntimeFetching = false; // Inter is bundled.

  if (!await _initFirebase()) {
    runApp(const SetupRequiredApp());
    return;
  }

  await Hive.initFlutter();
  final aiCache = await Hive.openBox<String>('ai_cache');
  final settings = await Hive.openBox<String>('settings');

  runApp(
    ProviderScope(
      // Errors are shown with a Retry button instead of retrying silently.
      retry: (_, _) => null,
      overrides: [
        aiCacheStoreProvider.overrideWithValue(HiveLocalStore(aiCache)),
        settingsStoreProvider.overrideWithValue(HiveLocalStore(settings)),
      ],
      child: const RabtaApp(),
    ),
  );
}

void _installErrorHandlers() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    appLogger.e(
      'Flutter error',
      error: details.exception,
      stackTrace: details.stack,
    );
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    appLogger.e('Uncaught error', error: error, stackTrace: stack);
    return true;
  };
}

Future<bool> _initFirebase() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e, s) {
    appLogger.e('Firebase is not configured', error: e, stackTrace: s);
    return false;
  }
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );
  try {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: _appCheckDebug
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
    );
  } catch (e, s) {
    // App Check protects the backend; its absence must not block the app.
    appLogger.w('App Check not active', error: e, stackTrace: s);
  }
  return true;
}
