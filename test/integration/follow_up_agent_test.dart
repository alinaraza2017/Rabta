import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rabta/core/errors/app_exception.dart';
import 'package:rabta/core/services/ai/agent_loop.dart';
import 'package:rabta/features/partners/domain/interaction.dart';
import 'package:rabta/features/pipeline/domain/stage_id.dart';
import 'package:rabta/features/plans/domain/plan.dart';

import '../helpers/fakes.dart';
import '../helpers/harness.dart';

class _Answer implements AgentSession {
  _Answer(this.drafts);
  final List<Map<String, String>> drafts;

  @override
  Future<AgentTurn> next(
    List<Map<String, Object?>> responses, {
    required bool allowTools,
  }) async => AgentTurn(text: jsonEncode(drafts));
}

Map<String, String> _draft(String id, {String priority = 'medium'}) => {
  'partnerId': id,
  'reason': 'r',
  'priority': priority,
  'message': 'Hello $id',
};

void main() {
  late Harness h;
  setUp(() async {
    h = Harness();
    await h.partners.saveAll([
      partner(
        'due',
        stage: StageId.negotiating,
        lastContactAt: DateTime(2026, 5, 8),
        nextFollowUpAt: DateTime(2026, 5, 9),
      ),
      partner(
        'due2',
        stage: StageId.contacted,
        lastContactAt: DateTime(2026, 5, 7),
        nextFollowUpAt: DateTime(2026, 5, 10),
      ),
      partner('later', nextFollowUpAt: DateTime(2026, 5, 20)),
    ]);
    await h.partners.logInteraction(
      (await h.partners.get('due'))!,
      Interaction(
        id: 'i1',
        partnerId: 'due',
        partnerName: 'Partner due',
        channel: Channel.call,
        date: DateTime(2026, 5, 8),
        note: 'Asked for a quote',
      ),
    );
  });

  test('runs the tool loop and drafts only for due partners', () async {
    final output = (await h.agent()).getOrThrow();
    expect(output.value.map((s) => s.partner.id), ['due', 'due2']);
    expect(output.fromCache, isFalse);

    final run = h.client.lastAgentResult!;
    expect(run.steps, 3);
    expect(run.toolCalls.map((c) => c.name), [
      'getPartnersDue',
      'getInteractionHistory',
      'getInteractionHistory',
    ]);
    expect(await h.used, 2);
  });

  test('invented, duplicate and empty drafts are dropped', () async {
    h.client.session = _Answer([
      _draft('due'),
      _draft('due', priority: 'high'),
      _draft('ghost'),
      _draft('later'),
      {..._draft('due2'), 'message': ' '},
    ]);
    final output = (await h.agent()).getOrThrow();
    expect(output.value.map((s) => s.partner.id), ['due']);
  });

  test('high priority comes first', () async {
    h.client.session = _Answer([
      _draft('due', priority: 'low'),
      _draft('due2', priority: 'high'),
    ]);
    final output = (await h.agent()).getOrThrow();
    expect(output.value.first.partner.id, 'due2');
  });

  test('no due partners means no AI call', () async {
    await h.partners.delete('due');
    await h.partners.delete('due2');
    expect((await h.agent()).getOrThrow().value, isEmpty);
    expect(h.client.prompts, isEmpty);
  });

  test('same input is served from cache without using the quota', () async {
    await h.agent();
    final again = (await h.agent()).getOrThrow();
    expect(again.fromCache, isTrue);
    expect(again.value, hasLength(2));
    expect(h.client.prompts, hasLength(1));
    expect(await h.used, 2);
  });

  test('plan limit caps the drafts, then blocks', () async {
    h.plan = Plan.free;
    await h.usage.add('2026-05', 19);
    expect((await h.agent()).getOrThrow().value, hasLength(1));
    final blocked = await h.agent(refresh: true);
    expect(blocked.errorOrNull, isA<PlanLimitException>());
  });
}
