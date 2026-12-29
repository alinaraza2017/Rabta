import 'dart:typed_data';

import '../../../core/errors/app_exception.dart';
import '../../../core/errors/result.dart';
import '../../../core/services/ai/ai_schema.dart';
import '../../../core/services/ai/ai_service.dart';
import '../../../core/services/ai/prompts.dart';
import '../../../core/services/clock.dart';
import '../../../core/utils/dates.dart';
import '../../events/domain/event.dart';
import '../../followups/domain/follow_up_agent.dart' show CurrentProfile;
import '../../messaging/domain/partner_facts.dart';
import '../../partners/domain/partner.dart';
import '../../partners/domain/partner_repository.dart';
import '../../pipeline/domain/pipeline_stage.dart';
import '../../pipeline/domain/stage_id.dart';
import 'mou.dart';
import 'mou_repository.dart';
import 'templates/mou_template.dart';
import 'templates/mou_template_factory.dart';

typedef MouText = ({
  List<String> ourObligations,
  List<String> partnerObligations,
  List<String> terms,
});

class DraftMouText {
  const DraftMouText(this._ai, this._profile);
  final AiService _ai;
  final CurrentProfile _profile;

  static const _clauses = AiSchema.array(AiSchema.string());
  static const schema = AiSchema.object({
    'ourObligations': _clauses,
    'partnerObligations': _clauses,
    'terms': _clauses,
  }, name: 'mou_text');

  Future<Result<AiOutput<MouText>>> call({
    required Partner partner,
    required List<String> deliverables,
    required DateTime start,
    required DateTime end,
    Event? event,
    bool refresh = false,
  }) => Result.guard(() async {
    if (deliverables.isEmpty) {
      throw const ValidationException('Add at least one deliverable.');
    }
    _checkPeriod(start, end);
    final facts = messageFacts(
      profile: await _profile(),
      partner: partner,
      event: event,
    );
    final output = await _ai.json(
      '''
Draft clauses for a simple event collaboration MOU (draft for review).
- ourObligations: 3 to 5 duties of our organisation.
- partnerObligations: 3 to 5 duties of the partner, covering every deliverable.
- terms: 3 to 5 general terms such as changes, cancellation and disputes. No payment amounts unless given.
Each clause is one plain sentence without numbering.
Period: ${Dates.day(start)} to ${Dates.day(end)}
$facts
Deliverables:
${Prompts.data(deliverables.join('\n'))}''',
      schema,
      refresh: refresh,
    );
    return output.map(
      (j) => (
        ourObligations: _lines(j['ourObligations']),
        partnerObligations: _lines(j['partnerObligations']),
        terms: _lines(j['terms']),
      ),
    );
  });

  static List<String> _lines(Object? value) => [
    for (final v in value! as List<Object?>)
      if ((v! as String).trim().isNotEmpty) (v as String).trim(),
  ];
}

void _checkPeriod(DateTime start, DateTime end) {
  if (Dates.daysBetween(start, end) < 0) {
    throw const ValidationException('The end date is before the start date.');
  }
}

class SaveMou {
  const SaveMou(this._repo);
  final MouRepository _repo;

  Future<Result<void>> call(Mou mou) => Result.guard(() {
    _checkPeriod(mou.startDate, mou.endDate);
    if (mou.organisation.trim().isEmpty) {
      throw const ValidationException(
        'Add your organisation name in Settings first.',
      );
    }
    if (mou.ourObligations.isEmpty || mou.partnerObligations.isEmpty) {
      throw const ValidationException('Add obligations for both parties.');
    }
    return _repo.save(mou);
  });
}

class BuildMouPdf {
  const BuildMouPdf(this._loadFonts);
  final Future<MouFonts> Function() _loadFonts;

  Future<Result<Uint8List>> call(Mou mou) => Result.guard(
    () async =>
        MouTemplateFactory.create(mou.partnerType)
            .build(mou, await _loadFonts()),
  );
}

/// Draft -> Sent -> Signed. Signing also advances the partner when the
/// pipeline allows it; the returned flag says whether that happened.
class SetMouStatus {
  const SetMouStatus(this._mous, this._partners, this._clock);
  final MouRepository _mous;
  final PartnerRepository _partners;
  final Clock _clock;

  Future<Result<({Mou mou, bool partnerMoved})>> call(
    String mouId,
    MouStatus status,
  ) => Result.guard(() async {
    final mou = await _mous.get(mouId) ?? (throw const NotFoundException());
    if (mou.status == MouStatus.signed) {
      throw const ValidationException('A signed MOU cannot be changed.');
    }
    final signed = status == MouStatus.signed;
    final updated = mou.copyWith(
      status: status,
      signedAt: signed ? _clock() : null,
    );
    await _mous.save(updated);
    if (!signed) return (mou: updated, partnerMoved: false);

    final partner = await _partners.get(mou.partnerId);
    final moves =
        partner != null &&
        PipelineStage.of(partner.stage).canMoveTo(StageId.mouSigned);
    if (moves) {
      await _partners.save(
        partner.copyWith(stage: StageId.mouSigned, nextFollowUpAt: null),
      );
    }
    return (mou: updated, partnerMoved: moves);
  });
}

class DeleteMou {
  const DeleteMou(this._repo);
  final MouRepository _repo;

  Future<Result<void>> call(String id) => Result.guard(() => _repo.delete(id));
}
