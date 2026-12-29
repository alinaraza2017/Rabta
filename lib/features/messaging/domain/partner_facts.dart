import '../../../core/services/ai/prompts.dart';
import '../../../core/utils/dates.dart';
import '../../auth/domain/user_profile.dart';
import '../../events/domain/event.dart';
import '../../partners/domain/interaction.dart';
import '../../partners/domain/partner.dart';
import '../../pipeline/domain/pipeline_stage.dart';

/// The facts a prompt may use. Phone and email are never sent to the model.
String messageFacts({
  required UserProfile profile,
  required Partner partner,
  Event? event,
}) => Prompts.data(
  Prompts.facts({
    'Our name': profile.name,
    'Our organisation': profile.organisation,
    'Our niche': profile.niche,
    'Partner': partner.name,
    'Partner type': partner.type.label,
    'Partner city': partner.city,
    'Contact person': partner.contactPerson,
    'Stage': PipelineStage.of(partner.stage).label,
    'Notes': partner.notes,
    if (event != null) ...{
      'Event': event.title,
      'Event date': Dates.day(event.date),
      'Event venue': event.venue,
      'Event description': event.description,
    },
  }),
);

Map<String, Object?> interactionFacts(Interaction i) => {
  'date': Dates.day(i.date),
  'channel': i.channel.label,
  'from': i.direction == Direction.inbound ? 'partner' : 'us',
  'note': i.note,
};
