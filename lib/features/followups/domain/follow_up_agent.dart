import '../../../core/errors/app_exception.dart';
import '../../../core/errors/result.dart';
import '../../../core/services/ai/ai_client.dart';
import '../../../core/services/ai/ai_schema.dart';
import '../../../core/services/ai/ai_service.dart';
import '../../../core/services/ai/prompts.dart';
import '../../../core/services/clock.dart';
import '../../../core/utils/dates.dart';
import '../../auth/domain/user_profile.dart';
import '../../events/domain/event_repository.dart';
import '../../messaging/domain/partner_facts.dart';
import '../../partners/domain/partner.dart';
import '../../partners/domain/partner_repository.dart';
import '../../pipeline/domain/pipeline_stage.dart';

enum Priority { high, medium, low }

class FollowUpSuggestion {
  const FollowUpSuggestion({
    required this.partner,
    required this.reason,
    required this.priority,
    required this.message,
  });

  final Partner partner;
  final String reason;
  final Priority priority;
  final String message;
}

typedef CurrentProfile = Future<UserProfile> Function();

/// Agent that decides who needs a follow-up today and drafts each message.
/// It can only read: approving and sending always stays with the user.
class RunFollowUpAgent {
  const RunFollowUpAgent({
    required this.partners,
    required this.events,
    required this.ai,
    required this.profile,
    required this.clock,
  });

  final PartnerRepository partners;
  final EventRepository events;
  final AiService ai;
  final CurrentProfile profile;
  final Clock clock;

  static const maxDrafts = 10;

  static const schema = AiSchema.array(
    AiSchema.object({
      'partnerId': AiSchema.string(),
      'reason': AiSchema.string(),
      'priority': AiSchema.string(enumValues: ['high', 'medium', 'low']),
      'message': AiSchema.string(),
    }),
    name: 'follow_ups',
  );

  Future<Result<AiOutput<List<FollowUpSuggestion>>>> call({
    bool refresh = false,
  }) => Result.guard(() async {
    final now = clock();
    final due = {
      for (final p in await partners.getAll())
        if (p.isDue(now)) p.id: p,
    };
    if (due.isEmpty) return const AiOutput([]);
    final ordered = due.values.toList()
      ..sort((a, b) => a.nextFollowUpAt!.compareTo(b.nextFollowUpAt!));
    final me = await profile();

    final seen = <String>{};
    final output = await ai.agentDrafts(
      // Any change to the due partners or a new day makes a new run.
      cacheKey: [
        'followups',
        Dates.day(now),
        for (final p in ordered)
          '${p.id}@${p.lastContactAt?.millisecondsSinceEpoch}:${p.stage.name}',
      ].join('|'),
      maxDrafts: maxDrafts,
      refresh: refresh,
      schema: schema,
      goal: (limit) => _goal(me, now, limit),
      tools: (limit) => _tools(ordered.take(limit).toList(), now),
      // Drop invented or repeated partners.
      accept: (d) =>
          due.containsKey(d['partnerId']) &&
          (d['message'] as String).trim().isNotEmpty &&
          seen.add(d['partnerId'] as String),
    );
    return output.map(
      (drafts) => [
        for (final d in drafts)
          if (due[d['partnerId']] case final Partner p)
            FollowUpSuggestion(
              partner: p,
              reason: d['reason'] as String,
              priority: Priority.values.byName(d['priority'] as String),
              message: d['message'] as String,
            ),
      ]..sort((a, b) => a.priority.index.compareTo(b.priority.index)),
    );
  });

  String _goal(UserProfile me, DateTime now, int limit) =>
      '''
Goal: prepare today's follow-ups (today is ${Dates.day(now)}).
1. Call getPartnersDue once.
2. Call getInteractionHistory for every partner you got, all in the same turn.
3. If a partner has eventIds, you may call getEventDetails, all in one turn.
4. Then answer with ONLY a JSON array, at most $limit items:
[{"partnerId": "...", "reason": "...", "priority": "high|medium|low", "message": "..."}]
- reason: one short sentence for us on why to follow up now.
- priority: high for negotiations or long overdue partners.
- message: 2 to 4 sentences, ready to send on WhatsApp, continuing the last conversation. Sign with our name when known.
About us:
${Prompts.data(Prompts.facts({'Our name': me.name, 'Our organisation': me.organisation, 'Our niche': me.niche}))}''';

  List<AgentTool> _tools(List<Partner> due, DateTime now) {
    final ids = {for (final p in due) p.id};
    return [
      AgentTool(
        name: 'getPartnersDue',
        description: 'Lists partners whose follow-up is due today or overdue.',
        run: (_) async {
          final all = await events.getAll();
          return {
            'partners': [
              for (final p in due)
                {
                  'id': p.id,
                  'name': p.name,
                  'type': p.type.label,
                  'contactPerson': p.contactPerson,
                  'city': p.city,
                  'stage': PipelineStage.of(p.stage).label,
                  'daysOverdue': Dates.daysBetween(p.nextFollowUpAt!, now),
                  if (p.lastContactAt != null)
                    'lastContact': Dates.day(p.lastContactAt!),
                  'eventIds': [
                    for (final e in all)
                      if (e.partnerIds.contains(p.id)) e.id,
                  ],
                },
            ],
          };
        },
      ),
      AgentTool(
        name: 'getInteractionHistory',
        description: 'Returns the last 10 interactions with a partner.',
        parameters: const {
          'partnerId': AiSchema.string(description: 'id from getPartnersDue'),
        },
        run: (args) async {
          final id = args['partnerId'];
          if (id is! String || !ids.contains(id)) {
            throw const NotFoundException(message: 'Unknown partnerId');
          }
          return {
            'interactions': [
              for (final i in await partners.history(id)) interactionFacts(i),
            ],
          };
        },
      ),
      AgentTool(
        name: 'getEventDetails',
        description: 'Returns title, date, venue and description of an event.',
        parameters: const {'eventId': AiSchema.string()},
        run: (args) async {
          final id = args['eventId'];
          final event = id is String && id.isNotEmpty
              ? await events.get(id)
              : null;
          if (event == null) {
            throw const NotFoundException(message: 'Unknown eventId');
          }
          return {
            'title': event.title,
            'date': Dates.day(event.date),
            'venue': event.venue,
            'description': event.description,
          };
        },
      ),
    ];
  }
}
