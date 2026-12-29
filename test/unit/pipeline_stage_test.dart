import 'package:flutter_test/flutter_test.dart';
import 'package:rabta/core/errors/app_exception.dart';
import 'package:rabta/features/followups/domain/follow_up_strategy.dart';
import 'package:rabta/features/pipeline/domain/stage_id.dart';
import 'package:rabta/features/pipeline/domain/stage_rules.dart';

const _allowed = {
  StageId.toContact: {StageId.contacted, StageId.replied, StageId.lost},
  StageId.contacted: {StageId.replied, StageId.negotiating, StageId.lost},
  StageId.replied: {StageId.negotiating, StageId.mouSigned, StageId.lost},
  StageId.negotiating: {StageId.replied, StageId.mouSigned, StageId.lost},
  StageId.mouSigned: {StageId.delivered, StageId.lost},
  StageId.delivered: {StageId.negotiating},
  StageId.lost: {StageId.toContact, StageId.contacted},
};

void main() {
  // Every one of the 49 from/to combinations.
  for (final from in StageId.values) {
    for (final to in StageId.values) {
      final ok = _allowed[from]!.contains(to);
      test('${from.name} -> ${to.name} is ${ok ? 'allowed' : 'rejected'}', () {
        if (ok) {
          expect(StageRules.move(from, to), to);
        } else {
          expect(
            () => StageRules.move(from, to),
            throwsA(isA<InvalidStageTransitionException>()),
          );
        }
      });
    }
  }

  test('labels and colours are unique per stage', () {
    expect(StageId.values.map(StageRules.label).toSet(), hasLength(7));
    expect(StageId.values.map(StageRules.color).toSet(), hasLength(7));
  });

  test('each stage uses the right follow-up strategy', () {
    expect(
      StageRules.followUpStrategy(StageId.contacted),
      isA<ColdLeadStrategy>(),
    );
    expect(
      StageRules.followUpStrategy(StageId.replied),
      isA<WarmLeadStrategy>(),
    );
    expect(
      StageRules.followUpStrategy(StageId.negotiating),
      isA<NegotiationStrategy>(),
    );
    for (final closed in [StageId.mouSigned, StageId.delivered, StageId.lost]) {
      expect(StageRules.followUpStrategy(closed), isNull);
    }
  });
}
