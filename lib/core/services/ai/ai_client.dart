import 'dart:typed_data';

import 'ai_schema.dart';

typedef AiImage = ({Uint8List bytes, String mimeType});

/// Adapter pattern: the app talks to this interface. `GeminiAiClient` adapts
/// Firebase AI Logic to it and `FakeAiClient` serves tests and offline demos.
abstract interface class AiClient {
  Future<String> generate(String prompt);

  /// The returned map is already validated against [schema].
  Future<Map<String, dynamic>> generateJson(
    String prompt,
    AiSchema schema, {
    AiImage? image,
  });

  /// Lets the model work towards [goal], calling [tools] as it needs.
  Future<AgentResult> runAgent(String goal, List<AgentTool> tools);
}

/// A Dart function the model may call. Tools used here are read-only.
class AgentTool {
  const AgentTool({
    required this.name,
    required this.description,
    required this.run,
    this.parameters = const {},
  });

  final String name;
  final String description;
  final Map<String, AiSchema> parameters;
  final Future<Map<String, Object?>> Function(Map<String, Object?> args) run;
}

typedef ToolCall = ({String name, Map<String, Object?> args});

class AgentResult {
  const AgentResult({
    required this.text,
    required this.toolCalls,
    required this.steps,
  });

  final String text;
  final List<ToolCall> toolCalls;
  final int steps;
}
