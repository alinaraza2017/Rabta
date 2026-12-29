// Renders the main screens with demo data into docs/screenshots:
//   flutter test --update-goldens tool/screenshots/screenshots_test.dart
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:rabta/app.dart';
import 'package:rabta/core/theme/app_text_styles.dart';
import 'package:rabta/features/plans/domain/plan.dart';

import '../../test/helpers/app_harness.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await GoogleFonts.pendingFonts([
      AppTextStyles.display,
      AppTextStyles.title,
      AppTextStyles.body,
      AppTextStyles.bodyStrong,
      AppTextStyles.caption,
    ]);
    final root = Platform.environment['FLUTTER_ROOT'];
    final icons = File(
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ).readAsBytesSync();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.sublistView(icons)))).load();
    await pumpEventQueue();
  });

  Future<AppHarness> start(WidgetTester tester, Size size) async {
    final h = AppHarness();
    await h.saveProfile(plan: PlanId.pro);
    await h.seed();
    tester.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await h.pump(tester);
    return h;
  }

  Future<void> open(WidgetTester tester, String path) async {
    GoRouter.of(tester.element(find.byType(Navigator).first)).go(path);
    await tester.pumpAndSettle();
  }

  Future<void> shot(WidgetTester tester, String name) => expectLater(
    find.byType(RabtaApp),
    matchesGoldenFile('../../docs/screenshots/$name.png'),
  );

  const phone = Size(411, 891);

  testWidgets('phone', (tester) async {
    await start(tester, phone);
    for (final (name, path) in [
      ('dashboard', '/dashboard'),
      ('pipeline', '/pipeline'),
      ('events', '/events'),
      ('partner', '/partners/demo_p1'),
      ('mou', '/mous/demo_m1'),
      ('pitch', '/pitch?partner=demo_p1'),
      ('plans', '/plans'),
      ('more', '/more'),
    ]) {
      await open(tester, path);
      await shot(tester, name);
    }
    await open(tester, '/follow-ups');
    await tester.tap(find.byKey(const Key('run_agent')));
    await tester.pumpAndSettle();
    await shot(tester, 'follow_ups');
    await tester.tap(find.text('Tap to review').first);
    await tester.pumpAndSettle();
    await shot(tester, 'ai_draft');
  });

  testWidgets('dark', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await start(tester, phone);
    await shot(tester, 'dashboard_dark');
  });

  testWidgets('tablet', (tester) async {
    await start(tester, const Size(1024, 768));
    await open(tester, '/pipeline');
    await tester.tap(find.byKey(const Key('toggle_view')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('partner_list')));
    await tester.pumpAndSettle();
    await shot(tester, 'tablet');
  });

  testWidgets('login', (tester) async {
    tester.view
      ..physicalSize = phone * 2
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await AppHarness(signedIn: false).pump(tester);
    await shot(tester, 'login');
  });
}
