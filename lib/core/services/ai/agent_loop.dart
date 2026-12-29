import '../../errors/app_exception.dart';
import '../../errors/exception_mapper.dart';
import '../logger.dart';
import 'ai_client.dart';

/// One model turn: either tool calls or the final text.
class AgentTurn {
  const AgentTurn({this.calls = const [], this.text});
  final List<ToolCall> calls;
  final String? text;
}

/// A running conversation with a model. [responses] answer the previous
/// turn's calls, in the same order.
abstract interface class AgentSession {
  Future<AgentTurn> next(
    List<Map<String, Object?>> responses, {
    required bool allowTools,
  });
}

/// prompt -> tool calls -> run Dart functions -> return results -> repeat,
/// for at most [maxSteps] model turns. Shared by the real and fake clients so
/// tests exercise the same loop that runs in production.
class AgentLoop {
  const AgentLoop({this.maxSteps = 5});
  final int maxSteps;

  Future<AgentResult> run(AgentSession session, List<AgentTool> tools) async {
    final trace = <ToolCall>[];
    var responses = const <Map<String, Object?>>[];
    for (var step = 1; step <= maxSteps; step++) {
      final turn = await session.next(responses, allowTools: step < maxSteps);
      if (turn.calls.isEmpty) {
        final text = turn.text?.trim() ?? '';
        if (text.isEmpty) {
          throw const AiInvalidResponseException(cause: 'empty final answer');
        }
        return AgentResult(text: text, toolCalls: trace, steps: step);
      }
      trace.addAll(turn.calls);
      responses = await Future.wait([
        for (final call in turn.calls) _execute(call, tools),
      ]);
    }
    throw const AiInvalidResponseException(cause: 'agent step limit reached');
  }

  /// Tool problems are reported to the model, which can then adapt.
  Future<Map<String, Object?>> _execute(
    ToolCall call,
    List<AgentTool> tools,
  ) async {
    final tool = tools.where((t) => t.name == call.name).firstOrNull;
    if (tool == null) return {'error': 'Unknown tool ${call.name}'};
    try {
      return await tool.run(call.args);
    } catch (e, s) {
      appLogger.w('Tool ${call.name} failed', error: e, stackTrace: s);
      return {'error': mapException(e).message};
    }
  }
}
