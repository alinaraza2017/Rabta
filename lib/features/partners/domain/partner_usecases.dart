import '../../../core/errors/app_exception.dart';
import '../../../core/errors/result.dart';
import '../../../core/services/clock.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/ids.dart';
import '../../../core/utils/validators.dart';
import '../../pipeline/domain/stage_id.dart';
import '../../pipeline/domain/pipeline_stage.dart';
import '../../plans/domain/plan.dart';
import 'interaction.dart';
import 'partner.dart';
import 'partner_repository.dart';

typedef CurrentPlan = Future<Plan> Function();

/// First problem with [p], or null when it can be stored.
String? validatePartner(Partner p) =>
    Validators.name(p.name) ??
    Validators.optionalPhone(p.phone) ??
    Validators.optionalEmail(p.email) ??
    Validators.optionalUrl(p.instagramUrl) ??
    Validators.optionalUrl(p.linkedinUrl) ??
    Validators.maxLength(p.contactPerson, 80, field: 'Contact person') ??
    Validators.maxLength(p.city, 80, field: 'City') ??
    Validators.maxLength(p.notes, 2000, field: 'Notes');

class CreatePartner {
  const CreatePartner(this._repo, this._plan);
  final PartnerRepository _repo;
  final CurrentPlan _plan;

  Future<Result<Partner>> call(Partner partner) => Result.guard(() async {
    final error = validatePartner(partner);
    if (error != null) throw ValidationException(error);
    (await _plan()).ensureCanAddPartners(await _repo.count());
    await _repo.save(partner);
    return partner;
  });
}

class UpdatePartner {
  const UpdatePartner(this._repo);
  final PartnerRepository _repo;

  Future<Result<Partner>> call(Partner partner) => Result.guard(() async {
    final error = validatePartner(partner);
    if (error != null) throw ValidationException(error);
    await _repo.save(partner);
    return partner;
  });
}

typedef PartnerCleanup = Future<void> Function(String partnerId);

/// Deletes a partner, then what other features stored about it. MOUs stay,
/// because they are records of an agreement.
class DeletePartner {
  const DeletePartner(this._repo, [this._cleanups = const []]);
  final PartnerRepository _repo;
  final List<PartnerCleanup> _cleanups;

  Future<Result<void>> call(String id) => Result.guard(() async {
    await _repo.delete(id);
    for (final cleanup in _cleanups) {
      // The partner is gone already; a leftover file is not a failure.
      await Result.guard(() => cleanup(id));
    }
  });
}

/// Moves a partner along the pipeline and reschedules its follow-up.
class ChangeStage {
  const ChangeStage(this._repo, this._clock);
  final PartnerRepository _repo;
  final Clock _clock;

  Future<Result<Partner>> call(String partnerId, StageId to) =>
      Result.guard(() async {
        final partner =
            await _repo.get(partnerId) ?? (throw const NotFoundException());
        final stage = PipelineStage.of(partner.stage).transitionTo(to).id;
        final updated = partner.copyWith(
          stage: stage,
          nextFollowUpAt: scheduleFollowUp(
            stage,
            partner.lastContactAt,
            _clock(),
          ),
        );
        await _repo.save(updated);
        return updated;
      });
}

/// Applies the stage's strategy; stages without one are not scheduled.
DateTime? scheduleFollowUp(
  StageId stage,
  DateTime? lastContactAt,
  DateTime now,
) =>
    PipelineStage.of(stage).followUpStrategy
        ?.nextFollowUpAt(lastContactAt ?? now);

/// Records a touchpoint. A first message moves "To contact" to "Contacted"
/// and a reply moves an unanswered partner to "Replied".
class LogInteraction {
  const LogInteraction(this._repo, this._clock);
  final PartnerRepository _repo;
  final Clock _clock;

  Future<Result<Partner>> call({
    required String partnerId,
    required Channel channel,
    required DateTime date,
    Direction direction = Direction.outbound,
    String note = '',
  }) => Result.guard(() async {
    final now = _clock();
    if (Dates.daysBetween(now, date) > 0) {
      throw const ValidationException('The date cannot be in the future.');
    }
    final tooLong = Validators.maxLength(note, 2000, field: 'Note');
    if (tooLong != null) throw ValidationException(tooLong);

    final partner =
        await _repo.get(partnerId) ?? (throw const NotFoundException());
    final inbound = direction == Direction.inbound;
    final stage = _advance(partner.stage, inbound: inbound);
    final lastContact = _latest(partner.lastContactAt, date);
    final updated = partner.copyWith(
      stage: stage,
      lastContactAt: lastContact,
      lastReplyAt: inbound
          ? _latest(partner.lastReplyAt, date)
          : partner.lastReplyAt,
      nextFollowUpAt: scheduleFollowUp(stage, lastContact, now),
    );
    await _repo.logInteraction(
      updated,
      Interaction(
        id: newId(),
        partnerId: partner.id,
        partnerName: partner.name,
        channel: channel,
        direction: direction,
        note: note.trim(),
        date: date,
      ),
    );
    return updated;
  });

  static StageId _advance(StageId from, {required bool inbound}) {
    final stage = PipelineStage.of(from);
    return switch (from) {
      StageId.toContact ||
      StageId.contacted when inbound => stage.transitionTo(StageId.replied).id,
      StageId.toContact => stage.transitionTo(StageId.contacted).id,
      _ => from,
    };
  }

  static DateTime _latest(DateTime? a, DateTime b) =>
      a != null && a.isAfter(b) ? a : b;
}
