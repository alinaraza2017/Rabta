import 'package:flutter_test/flutter_test.dart';
import 'package:rabta/core/errors/app_exception.dart';
import 'package:rabta/features/followups/domain/follow_up_strategy.dart';
import 'package:rabta/features/pipeline/domain/stage_id.dart';
import 'package:rabta/features/pipeline/domain/pipeline_stage.dart';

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
          expect(PipelineStage.of(from).transitionTo(to).id, to);
        } else {
          expect(
            () => PipelineStage.of(from).transitionTo(to),
            throwsA(isA<InvalidStageTransitionException>()),
          );
        }
      });
    }
  }

  test('of() returns the stage with that id', () {
    for (final id in StageId.values) {
      expect(PipelineStage.of(id).id, id);
    }
  });

  test('labels and colours are unique per stage', () {
    expect(PipelineStage.all.map((s) => s.label).toSet(), hasLength(7));
    expect(PipelineStage.all.map((s) => s.color).toSet(), hasLength(7));
  });

  test('each stage uses the right follow-up strategy', () {
    expect(
      PipelineStage.of(StageId.contacted).followUpStrategy,
      isA<ColdLeadStrategy>(),
    );
    expect(
      PipelineStage.of(StageId.replied).followUpStrategy,
      isA<WarmLeadStrategy>(),
    );
    expect(
      PipelineStage.of(StageId.negotiating).followUpStrategy,
      isA<NegotiationStrategy>(),
    );
    for (final closed in [
      StageId.toContact,
      StageId.mouSigned,
      StageId.delivered,
      StageId.lost,
    ]) {
      expect(PipelineStage.of(closed).followUpStrategy, isNull);
    }
  });
}
