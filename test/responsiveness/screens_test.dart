import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart'
    show NavigationBar, NavigationRail;
import 'package:rabta/features/partners/presentation/partner_detail_view.dart';

import '../helpers/app_harness.dart';

/// Any RenderFlex overflow fails a widget test by itself, so visiting every
/// screen at each size with seeded data proves that nothing overflows.
void main() {
  const sizes = [Size(360, 640), Size(411, 891), Size(800, 1280)];
  const paths = [
    '/dashboard',
    '/pipeline',
    '/follow-ups',
    '/events',
    '/more',
    '/partners/new',
    '/partners/demo_p1',
    '/partners/demo_p1/edit',
    '/events/new',
    '/events/demo_e6',
    '/events/demo_e6/edit',
    '/mous',
    '/mous/new',
    '/mous/demo_m1',
    '/pitch',
    '/reply',
    '/tasks',
    '/import',
    '/plans',
    '/profile',
    '/settings',
  ];

  Future<void> open(WidgetTester tester, String path) async {
    final context = tester.element(find.byType(Navigator).first);
    GoRouter.of(context).go(path);
    await tester.pumpAndSettle();
  }

  for (final size in sizes) {
    final name = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('no overflow on any screen at $name', (tester) async {
      final h = AppHarness();
      await h.saveProfile();
      await h.seed();
      await h.pump(tester, size: size);
      for (final path in paths) {
        await open(tester, path);
        expect(tester.takeException(), isNull, reason: '$path at $name');
      }
    });

    testWidgets('auth screens fit at $name', (tester) async {
      await AppHarness(signedIn: false).pump(tester, size: size);
      for (final path in ['/login', '/signup', '/forgot-password']) {
        await open(tester, path);
        expect(tester.takeException(), isNull, reason: '$path at $name');
      }
    });
  }

  testWidgets('large text (1.5x) does not overflow a small phone', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final h = AppHarness();
    await h.saveProfile();
    await h.seed();
    await h.pump(tester, size: const Size(360, 640));
    for (final path in paths) {
      await open(tester, path);
      expect(tester.takeException(), isNull, reason: path);
    }
  });

  testWidgets('phones get a bottom bar, tablets a rail and two panes', (
    tester,
  ) async {
    final h = AppHarness();
    await h.saveProfile();
    await h.seed();
    await h.pump(tester, size: const Size(800, 1280));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    await open(tester, '/pipeline');
    await tester.tap(find.byKey(const Key('toggle_view')));
    await tester.pumpAndSettle();
    expect(find.text('Select a partner'), findsOneWidget);
    await tester.tap(find.byKey(const Key('partner_list')));
    await tester.pumpAndSettle();
    expect(find.byType(PartnerDetailView), findsOneWidget);
    expect(find.byKey(const Key('partner_list')), findsOneWidget);

    tester.view.physicalSize = const Size(411, 891);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
