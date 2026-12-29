import 'package:firebase_ai/firebase_ai.dart';

import 'agent_loop.dart';
import 'ai_call_policy.dart';
import 'ai_client.dart';
import 'ai_json.dart';
import 'ai_schema.dart';
import 'prompts.dart';

/// Change without touching code: `--dart-define=GEMINI_MODEL=<model id>`.
const geminiModel = String.fromEnvironment(
  'GEMINI_MODEL',
  defaultValue: 'gemini-3.8-flash',
);

/// Adapter pattern: adapts Firebase AI Logic (Gemini Developer API) to
/// [AiClient].
class GeminiAiClient implements AiClient {
  GeminiAiClient(
    this._ai, {
    this.policy = const AiCallPolicy(),
    this.loop = const AgentLoop(),
  });

  final FirebaseAI _ai;
  final AiCallPolicy policy;
  final AgentLoop loop;

  GenerativeModel _model({AiSchema? json, List<AgentTool>? tools}) =>
      _ai.generativeModel(
        model: geminiModel,
        systemInstruction: Content.system(Prompts.system),
        generationConfig: GenerationConfig(
          // Short business texts: low thinking keeps answers fast.
          thinkingConfig: ThinkingConfig.withThinkingLevel(ThinkingLevel.low),
          responseMimeType: json == null ? null : 'application/json',
          responseSchema: json == null ? null : toGeminiSchema(json),
        ),
        tools: tools == null
            ? null
            : [
                Tool.functionDeclarations([
                  for (final t in tools)
                    FunctionDeclaration(
                      t.name,
                      t.description,
                      parameters: t.parameters.map(
                        (k, v) => MapEntry(k, toGeminiSchema(v)),
                      ),
                    ),
                ]),
              ],
      );

  @override
  Future<String> generate(String prompt) => policy.run(() async {
    final response = await _model().generateContent([Content.text(prompt)]);
    final text = response.text?.trim() ?? '';
    if (text.isEmpty) throw FirebaseAIException('Empty response');
    return text;
  });

  @override
  Future<Map<String, dynamic>> generateJson(
    String prompt,
    AiSchema schema, {
    AiImage? image,
  }) => policy.run(() async {
    final response = await _model(json: schema).generateContent([
      Content.multi([
        TextPart(prompt),
        if (image != null) InlineDataPart(image.mimeType, image.bytes),
      ]),
    ]);
    return AiJson.parse(response.text ?? '', schema) as Map<String, dynamic>;
  });

  @override
  Future<AgentResult> runAgent(String goal, List<AgentTool> tools) =>
      loop.run(_GeminiSession(_model(tools: tools), policy, goal), tools);
}

/// Keeps the raw history: Gemini needs its own turns back unchanged.
class _GeminiSession implements AgentSession {
  _GeminiSession(this._model, this._policy, String goal)
    : _history = [Content.text(goal)];

  final GenerativeModel _model;
  final AiCallPolicy _policy;
  final List<Content> _history;
  List<FunctionCall> _pending = const [];

  @override
  Future<AgentTurn> next(
    List<Map<String, Object?>> responses, {
    required bool allowTools,
  }) async {
    if (_pending.isNotEmpty) {
      _history.add(
        Content.functionResponses([
          for (final (i, call) in _pending.indexed)
            FunctionResponse(call.name, responses[i], id: call.id),
        ]),
      );
    }
    final response = await _policy.run(
      () => _model.generateContent(
        _history,
        toolConfig: ToolConfig(
          functionCallingConfig: allowTools
              ? FunctionCallingConfig.auto()
              : FunctionCallingConfig.none(),
        ),
      ),
    );
    final content = response.candidates.firstOrNull?.content;
    if (content != null) _history.add(content);
    _pending = response.functionCalls.toList();
    return AgentTurn(
      calls: [for (final c in _pending) (name: c.name, args: c.args)],
      text: _pending.isEmpty ? response.text : null,
    );
  }
}

Schema toGeminiSchema(AiSchema s) => switch (s.type) {
  AiType.object => Schema.object(
    properties: s.properties.map((k, v) => MapEntry(k, toGeminiSchema(v))),
    optionalProperties: s.optional.toList(),
    description: s.description,
  ),
  AiType.array => Schema.array(
    items: toGeminiSchema(s.items!),
    description: s.description,
  ),
  AiType.string =>
    s.enumValues == null
        ? Schema.string(description: s.description)
        : Schema.enumString(
            enumValues: s.enumValues!,
            description: s.description,
          ),
};
