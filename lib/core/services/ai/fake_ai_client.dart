import 'dart:convert';

import 'agent_loop.dart';
import 'ai_client.dart';
import 'ai_schema.dart';

/// Adapter pattern: an [AiClient] without network, for tests and for offline
/// demos (`--dart-define=AI_MODE=fake`). Agents run through the real
/// [AgentLoop], so the app's tools are executed for real.
class FakeAiClient implements AiClient {
  FakeAiClient({this.error, this.text, this.json, this.session});

  /// Thrown by every call when set. Mutable so tests can fail and recover.
  Object? error;
  String? text;
  Map<String, dynamic>? json;
  AgentSession? session;

  final List<String> prompts = [];
  AiImage? lastImage;
  AgentResult? lastAgentResult;

  void _record(String prompt) {
    prompts.add(prompt);
    if (error != null) throw error!;
  }

  static String _fact(String prompt, String label, String fallback) =>
      RegExp(
        '^$label: (.+)\$',
        multiLine: true,
      ).firstMatch(prompt)?.group(1)?.trim() ??
      fallback;

  @override
  Future<String> generate(String prompt) async {
    _record(prompt);
    if (text != null) return text!;
    final contact = _fact(prompt, 'Contact person', 'team');
    final partner = _fact(prompt, 'Partner', 'your organisation');
    final organisation = _fact(prompt, 'Our organisation', 'our community');
    final event = _fact(prompt, 'Event', 'our next event');
    if (prompt.contains('Language: Urdu')) {
      return 'السلام علیکم! $organisation کی جانب سے ہم $partner کے ساتھ '
          '$event میں تعاون کرنا چاہتے ہیں۔ کیا اس ہفتے مختصر بات ہو سکتی ہے؟';
    }
    return 'Assalam o Alaikum $contact,\n\nI am writing from $organisation. '
        'We would love to have $partner with us for $event. Could we arrange '
        'a short call this week to discuss how we can work together?\n\n'
        'Best regards';
  }

  @override
  Future<Map<String, dynamic>> generateJson(
    String prompt,
    AiSchema schema, {
    AiImage? image,
  }) async {
    lastImage = image;
    _record(prompt);
    if (json != null) return json!;
    return switch (schema.name) {
      'reply_insight' => {
        'suggestedStage': 'negotiating',
        'summary': 'They are interested and asked for more details.',
        'nextStep': 'Send the sponsorship details',
      },
      'mou_text' => {
        'ourObligations': [
          'Provide the partner with visibility at the event.',
          'Share event plans and timings in advance.',
        ],
        'partnerObligations': [
          'Deliver the agreed items on time.',
          'Name one contact person for coordination.',
        ],
        'terms': [
          'Changes to this MOU must be agreed in writing by both parties.',
          'Either party may withdraw with 14 days of written notice.',
        ],
      },
      _ => throw UnsupportedError('No fake for "${schema.name}"'),
    };
  }

  @override
  Future<AgentResult> runAgent(String goal, List<AgentTool> tools) async {
    _record(goal);
    return lastAgentResult = await const AgentLoop().run(
      session ?? _FollowUpSession(),
      tools,
    );
  }
}

/// Plays the follow-up agent: list due partners, read histories, answer.
class _FollowUpSession implements AgentSession {
  int _step = 0;
  List<Map<String, Object?>> _partners = const [];

  @override
  Future<AgentTurn> next(
    List<Map<String, Object?>> responses, {
    required bool allowTools,
  }) async {
    switch (_step++) {
      case 0:
        return const AgentTurn(calls: [(name: 'getPartnersDue', args: {})]);
      case 1:
        _partners = [
          for (final p in responses.single['partners']! as List<Object?>)
            (p! as Map).cast<String, Object?>(),
        ];
        return AgentTurn(
          calls: [
            for (final p in _partners)
              (name: 'getInteractionHistory', args: {'partnerId': p['id']}),
          ],
        );
      default:
        return AgentTurn(
          text: jsonEncode([
            for (final p in _partners)
              {
                'partnerId': p['id'],
                'reason':
                    'No contact since ${p['lastContact'] ?? 'they were added'}',
                'priority': p['stage'] == 'Negotiating' ? 'high' : 'medium',
                'message':
                    'Assalam o Alaikum, following up on our conversation with '
                    '${p['name']}. Would you have a few minutes this week to '
                    'take it forward?',
              },
          ]),
        );
    }
  }
}
