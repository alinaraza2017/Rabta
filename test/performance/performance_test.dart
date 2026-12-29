import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabta/core/dev/demo_data.dart';
import 'package:rabta/core/dev/demo_seeder.dart';
import 'package:rabta/core/widgets/partner_card.dart';
import 'package:rabta/features/dashboard/domain/dashboard_stats.dart';
import 'package:rabta/features/partners/domain/partner.dart';
import 'package:rabta/features/partners/domain/partner_filter.dart';
import 'package:rabta/features/pipeline/domain/stage_id.dart';

import '../helpers/app_harness.dart';
import '../helpers/fakes.dart';

/// Slowest of several runs, in milliseconds.
double _worstMs(void Function() body) {
  var worst = 0;
  for (var i = 0; i < 20; i++) {
    final watch = Stopwatch()..start();
    body();
    if (watch.elapsedMicroseconds > worst) worst = watch.elapsedMicroseconds;
  }
  return worst / 1000;
}

void main() {
  final partners = DemoData(testNow, partnerCount: 2000).partners;

  void budget(String name, double limitMs, void Function() body) =>
      test('$name stays under $limitMs ms for 2,000 partners', () {
        final ms = _worstMs(body);
        printOnFailure('$name took $ms ms');
        // Visible in the test log as evidence for the report.
        // ignore: avoid_print
        print('PERF $name: ${ms.toStringAsFixed(2)} ms');
        expect(ms, lessThan(limitMs));
      });

  test('the data set has 2,000 partners', () {
    expect(partners, hasLength(2000));
  });

  budget(
    'text search',
    500,
    () => const PartnerFilter(query: 'lahore').apply(partners),
  );
  budget(
    'search with all filters',
    500,
    () => const PartnerFilter(
      query: 'tech',
      type: PartnerType.techCompany,
      stage: StageId.replied,
      city: 'Karachi',
    ).apply(partners),
  );
  budget(
    'dashboard statistics',
    500,
    () => DashboardStats.from(partners, const [], testNow),
  );
  budget('JSON decoding', 500, () {
    for (final p in partners) {
      Partner.fromJson(p.toJson());
    }
  });

  testWidgets('the list builds only visible cards and pages by 30', (
    tester,
  ) async {
    final h = AppHarness();
    await h.saveProfile();
    await DemoSeeder(h.db, 'u1', () => testNow).seedLarge();
    await h.pump(tester, size: const Size(411, 891));
    await tapVisible(tester, find.text('Pipeline'));
    await tapVisible(tester, find.byKey(const Key('toggle_view')));

    ListView list() => tester.widget(find.byKey(const Key('partner_list')));
    int? itemCount() =>
        (list().childrenDelegate as SliverChildBuilderDelegate).childCount;
    expect(itemCount(), 30);
    expect(tester.widgetList(find.byType(PartnerCard)).length, lessThan(20));

    await tester.drag(
      find.byKey(const Key('partner_list')),
      const Offset(0, -3000),
    );
    await tester.pumpAndSettle();
    expect(itemCount(), 60);

    final watch = Stopwatch()..start();
    await tester.enterText(
      find.byKey(const Key('partner_search')),
      'Multan Robotics',
    );
    await tester.pump();
    // ignore: avoid_print
    print('PERF search to frame: ${watch.elapsedMilliseconds} ms');
    expect(watch.elapsedMilliseconds, lessThan(500));
    expect(find.textContaining('Multan Robotics'), findsWidgets);
  });
}
