import 'package:flutter_test/flutter_test.dart';
import 'package:rabta/features/followups/domain/follow_up_strategy.dart';

import '../helpers/fakes.dart';

void main() {
  final last = DateTime(2026, 5, 30, 9, 15);

  test('cold leads: 3 days', () {
    expect(
      const ColdLeadStrategy().nextFollowUpAt(last),
      DateTime(2026, 6, 2, 9, 15),
    );
  });
  test('warm leads: 2 days', () {
    expect(
      const WarmLeadStrategy().nextFollowUpAt(last),
      DateTime(2026, 6, 1, 9, 15),
    );
  });
  test('negotiations: every day', () {
    expect(
      const NegotiationStrategy().nextFollowUpAt(last),
      DateTime(2026, 5, 31, 9, 15),
    );
  });

  test('a partner is due from the start of the day', () {
    bool due(DateTime? next) =>
        partner('1', nextFollowUpAt: next).isDue(testNow);
    expect(due(null), isFalse);
    expect(due(DateTime(2026, 5, 10)), isTrue);
    expect(due(DateTime(2026, 5, 11, 23, 59)), isTrue);
    expect(due(DateTime(2026, 5, 12)), isFalse);
  });
}
