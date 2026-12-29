import 'package:flutter_test/flutter_test.dart';
import 'package:rabta/core/errors/app_exception.dart';
import 'package:rabta/features/plans/domain/plan.dart';

void main() {
  test('Free allows exactly 25 partners', () {
    expect(() => Plan.free.ensureCanAddPartners(24), returnsNormally);
    expect(
      () => Plan.free.ensureCanAddPartners(25),
      throwsA(isA<PlanLimitException>()),
    );
    expect(
      () => Plan.free.ensureCanAddPartners(20, 6),
      throwsA(isA<PlanLimitException>()),
    );
  });
  test('Free allows 20 AI drafts a month', () {
    expect(Plan.free.remainingAiDrafts(0), 20);
    expect(Plan.free.remainingAiDrafts(99), 0);
    expect(() => Plan.free.ensureCanUseAi(19), returnsNormally);
    expect(
      () => Plan.free.ensureCanUseAi(20),
      throwsA(isA<PlanLimitException>()),
    );
  });
  test('paid plans are unlimited', () {
    for (final plan in [Plan.pro, Plan.team]) {
      expect(plan.remainingAiDrafts(10000), isNull);
      expect(() => plan.ensureCanAddPartners(10000, 500), returnsNormally);
      expect(() => plan.ensureCanUseAi(10000), returnsNormally);
    }
  });
  test('prices match the business model', () {
    expect(Plan.all.map((p) => p.priceRs), [0, 1500, 4000]);
  });
}
