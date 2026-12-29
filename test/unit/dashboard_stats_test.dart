import 'package:flutter_test/flutter_test.dart';
import 'package:rabta/features/dashboard/domain/dashboard_stats.dart';
import 'package:rabta/features/partners/domain/partner.dart';
import 'package:rabta/features/partners/domain/partner_filter.dart';
import 'package:rabta/features/pipeline/domain/stage_id.dart';

import '../helpers/fakes.dart';

void main() {
  test('stats count due partners, reply rate and stages', () {
    final s = DashboardStats.from(
      [
        partner('1'),
        partner('2', stage: StageId.contacted, lastContactAt: testNow),
        partner('3', stage: StageId.contacted, lastContactAt: testNow),
        partner(
          '4',
          stage: StageId.replied,
          lastContactAt: testNow,
          lastReplyAt: testNow,
          nextFollowUpAt: testNow,
        ),
      ],
      [],
      testNow,
    );
    expect(s.totalPartners, 4);
    expect(s.dueToday, 1);
    expect(s.replyRate, 33);
    expect(s.perStage[StageId.contacted], 2);
    expect(s.perStage[StageId.lost], 0);
  });

  test('an empty account has a zero reply rate', () {
    expect(DashboardStats.from([], [], testNow).replyRate, 0);
  });

  test('filters combine', () {
    final all = [
      partner('1', name: 'Karachi Biryani', city: 'Karachi'),
      partner('2', name: 'Lahore Tech', tags: ['AI'], stage: StageId.lost),
      partner('3', name: 'Lahore Foods', type: PartnerType.foodBrand),
    ];
    List<String> ids(PartnerFilter f) => [for (final p in f.apply(all)) p.id];
    expect(ids(const PartnerFilter()), ['1', '2', '3']);
    expect(ids(const PartnerFilter(query: ' lahore ')), ['2', '3']);
    expect(ids(const PartnerFilter(query: 'ai')), ['2']);
    expect(ids(const PartnerFilter(city: 'Karachi')), ['1']);
    expect(
      ids(const PartnerFilter(query: 'lahore', type: PartnerType.foodBrand)),
      ['3'],
    );
    expect(ids(const PartnerFilter(stage: StageId.lost)), ['2']);
  });
}
