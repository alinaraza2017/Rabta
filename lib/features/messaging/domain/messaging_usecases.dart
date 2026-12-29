import '../../../core/errors/app_exception.dart';
import '../../../core/errors/result.dart';
import '../../../core/services/ai/ai_client.dart';
import '../../../core/services/ai/ai_schema.dart';
import '../../../core/services/ai/ai_service.dart';
import '../../../core/services/ai/prompts.dart';
import '../../../core/services/clock.dart';
import '../../../core/services/external_launcher.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/ids.dart';
import '../../events/domain/event.dart';
import '../../followups/domain/follow_up_agent.dart' show CurrentProfile;
import '../../partners/domain/interaction.dart';
import '../../partners/domain/partner.dart';
import '../../partners/domain/partner_repository.dart';
import '../../partners/domain/partner_usecases.dart';
import '../../pipeline/domain/pipeline_stage.dart';
import '../../pipeline/domain/stage_id.dart';
import '../../tasks/domain/task_item.dart';
import '../../tasks/domain/task_repository.dart';
import 'partner_facts.dart';

enum Tone {
  formal('Formal'),
  friendly('Friendly');

  const Tone(this.label);
  final String label;
}

enum MessageLanguage {
  english('English'),
  urdu('Urdu');

  const MessageLanguage(this.label);
  final String label;
}

class WritePitch {
  const WritePitch(this._ai, this._profile);
  final AiService _ai;
  final CurrentProfile _profile;

  Future<Result<AiOutput<String>>> call({
    required Partner partner,
    Event? event,
    Tone tone = Tone.formal,
    MessageLanguage language = MessageLanguage.english,
    bool refresh = false,
  }) => Result.guard(() async {
    final facts = messageFacts(
      profile: await _profile(),
      partner: partner,
      event: event,
    );
    return _ai.text('''
Write a collaboration pitch from us to this partner, 80 to 130 words, ending with one clear next step.
Tone: ${tone.label}
Language: ${language.label}${language == MessageLanguage.urdu ? ' (Urdu script, right to left)' : ''}
$facts''', refresh: refresh);
  });
}

/// Rewrites one follow-up when the user is not happy with the draft.
class RewriteFollowUp {
  const RewriteFollowUp(this._ai, this._partners, this._profile);
  final AiService _ai;
  final PartnerRepository _partners;
  final CurrentProfile _profile;

  Future<Result<AiOutput<String>>> call(Partner partner, String previous) =>
      Result.guard(() async {
        final history = await _partners.history(partner.id, limit: 5);
        final facts = messageFacts(profile: await _profile(), partner: partner);
        return _ai.text('''
Write a new follow-up message to this partner, 2 to 4 sentences, ready to send on WhatsApp. Take a different angle from the previous draft.
$facts
Recent interactions:
${Prompts.data(history.map((i) => interactionFacts(i).values.join(' | ')).join('\n'))}
Previous draft:
${Prompts.data(previous)}''', refresh: true);
      });
}

class ReplyInsight {
  const ReplyInsight({
    required this.suggestedStage,
    required this.summary,
    required this.nextStep,
    this.nextStepDate,
  });

  final StageId suggestedStage;
  final String summary;
  final String nextStep;
  final DateTime? nextStepDate;
}

/// Reads a pasted reply or a screenshot of one.
class ReadReply {
  const ReadReply(this._ai, this._clock);
  final AiService _ai;
  final Clock _clock;

  static final schema = AiSchema.object(
    {
      'suggestedStage': AiSchema.string(
        enumValues: [
          for (final s in StageId.values)
            if (s != StageId.toContact) s.name,
        ],
      ),
      'summary': const AiSchema.string(description: 'One or two sentences'),
      'nextStep': const AiSchema.string(
        description: 'What we should do next, as a short task title',
      ),
      'nextStepDate': const AiSchema.string(
        description: 'YYYY-MM-DD, only when a date is stated or implied',
      ),
    },
    name: 'reply_insight',
    optional: {'nextStepDate'},
  );

  Future<Result<AiOutput<ReplyInsight>>> call({
    required Partner partner,
    String text = '',
    AiImage? image,
    bool refresh = false,
  }) => Result.guard(() async {
    if (text.trim().isEmpty && image == null) {
      throw const ValidationException('Paste a reply or choose a screenshot.');
    }
    if (text.length > 5000) {
      throw const ValidationException('Paste at most 5,000 characters.');
    }
    final now = _clock();
    final output = await _ai.json(
      '''
A partner replied to us${image == null ? '' : ' (see the attached screenshot)'}. Analyse the reply.
Today: ${Dates.day(now)}
Partner: ${partner.name.replaceAll('\n', ' ')}
Current stage: ${partner.stage.name}
Stages: contacted, replied (answered, no terms yet), negotiating (discussing terms, price or dates), mouSigned (agreement signed), delivered (collaboration finished), lost (clearly declined).
Reply:
${Prompts.data(text)}''',
      schema,
      image: image,
      refresh: refresh,
    );
    return output.map((j) => _parse(j, now));
  });

  static ReplyInsight _parse(Map<String, dynamic> j, DateTime now) {
    final date = DateTime.tryParse(j['nextStepDate'] as String? ?? '');
    return ReplyInsight(
      suggestedStage: StageId.values.byName(j['suggestedStage'] as String),
      summary: (j['summary'] as String).trim(),
      nextStep: (j['nextStep'] as String).trim(),
      // A past date is a misreading, not a plan.
      nextStepDate: date == null || Dates.daysBetween(now, date) < 0
          ? null
          : date,
    );
  }
}

/// Saves what the user confirmed: interaction, stage, schedule and task.
class ApplyReply {
  const ApplyReply(this._partners, this._tasks, this._clock);
  final PartnerRepository _partners;
  final TaskRepository _tasks;
  final Clock _clock;

  Future<Result<Partner>> call({
    required String partnerId,
    required Channel channel,
    required StageId stage,
    required String summary,
    String nextStep = '',
    DateTime? nextStepDate,
  }) => Result.guard(() async {
    final partner =
        await _partners.get(partnerId) ?? (throw const NotFoundException());
    final next = stage == partner.stage
        ? stage
        : PipelineStage.of(partner.stage).transitionTo(stage).id;
    final now = _clock();
    final scheduled = scheduleFollowUp(next, now, now);
    final updated = partner.copyWith(
      stage: next,
      lastContactAt: now,
      lastReplyAt: now,
      nextFollowUpAt: scheduled == null ? null : nextStepDate ?? scheduled,
    );
    await _partners.logInteraction(
      updated,
      Interaction(
        id: newId(),
        partnerId: partner.id,
        partnerName: partner.name,
        channel: channel,
        direction: Direction.inbound,
        date: now,
        note: summary.trim(),
      ),
    );
    if (nextStep.trim().isNotEmpty) {
      await _tasks.save(
        TaskItem(
          id: newId(),
          title: nextStep.trim(),
          createdAt: now,
          dueDate: nextStepDate,
          partnerId: partner.id,
        ),
      );
    }
    return updated;
  });
}

/// Opens WhatsApp or email with the approved text, then logs it. Nothing is
/// logged when the other app could not be opened.
class SendApprovedMessage {
  const SendApprovedMessage(this._launcher, this._log, this._clock);
  final ExternalLauncher _launcher;
  final LogInteraction _log;
  final Clock _clock;

  Future<Result<Partner>> call({
    required Partner partner,
    required Channel channel,
    required String message,
    String subject = '',
  }) => Result.guard(() async {
    if (message.trim().isEmpty) {
      throw const ValidationException('The message is empty.');
    }
    if (channel == Channel.email) {
      await _launcher.email(partner.email, subject: subject, body: message);
    } else {
      await _launcher.whatsApp(partner.phone, message);
    }
    final note = message.length > 2000 ? message.substring(0, 2000) : message;
    return (await _log(
      partnerId: partner.id,
      channel: channel,
      date: _clock(),
      note: note,
    )).getOrThrow();
  });
}
