import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabta/core/widgets/partner_card.dart';
import 'package:rabta/features/dashboard/presentation/stage_chart.dart';
import 'package:rabta/features/events/domain/event.dart';
import 'package:rabta/features/partners/domain/interaction.dart';
import 'package:rabta/features/pipeline/domain/stage_id.dart';

import '../helpers/app_harness.dart';
import '../helpers/fakes.dart';

void main() {
  late AppHarness h;

  setUp(() async {
    h = AppHarness();
    await h.saveProfile();
    await h.db
        .doc('users/u1/partners/a')
        .set(
          partner(
            'a',
            stage: StageId.contacted,
            nextFollowUpAt: DateTime(2026, 5, 20, 11),
          ).toJson(),
        );
    await h.db
        .doc('users/u1/events/e')
        .set(
          Event(
            id: 'e',
            title: 'DevFest',
            date: DateTime(2026, 5, 21, 10),
          ).toJson(),
        );
  });

  testWidgets('the calendar shows follow-up dates and events', (tester) async {
    await h.pump(tester, size: const Size(411, 1600));
    await tapVisible(tester, find.text('Events'));
    expect(find.text('Nothing planned on this day.'), findsOneWidget);

    await tapVisible(tester, find.text('20'));
    expect(find.byType(PartnerCard), findsOneWidget);

    await tapVisible(tester, find.text('21'));
    expect(find.byType(PartnerCard), findsNothing);
    // Once on the chosen day and once under upcoming events.
    expect(find.text('DevFest'), findsNWidgets(2));
  });

  testWidgets('the dashboard shows chart, events and activity', (tester) async {
    await h.db
        .doc('users/u1/interactions/i')
        .set(
          Interaction(
            id: 'i',
            partnerId: 'a',
            partnerName: 'Partner a',
            channel: Channel.call,
            note: 'Called about the hall',
            date: testNow,
          ).toJson(),
        );
    await h.pump(tester, size: const Size(411, 1600));
    expect(find.byType(StageChart), findsOneWidget);
    expect(find.byType(BarChart), findsOneWidget);
    expect(find.text('DevFest'), findsOneWidget);
    expect(find.textContaining('Called about the hall'), findsOneWidget);
  });
}
