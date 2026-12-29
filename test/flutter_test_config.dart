import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';
import 'package:rabta/core/theme/app_text_styles.dart';

/// Loads the bundled Inter files first so layout tests measure real text.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  Logger.level = Level.off;
  await GoogleFonts.pendingFonts([
    AppTextStyles.display,
    AppTextStyles.title,
    AppTextStyles.body,
    AppTextStyles.bodyStrong,
    AppTextStyles.caption,
  ]);
  await pumpEventQueue();
  await testMain();
}
