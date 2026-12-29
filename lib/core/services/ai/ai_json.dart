import 'dart:convert';

import '../../errors/app_exception.dart';
import 'ai_schema.dart';

/// Reads JSON from model output, tolerating code fences and stray prose, and
/// checks it against a schema.
abstract final class AiJson {
  static final _fence = RegExp(r'```(?:json)?\s*([\s\S]*?)```');

  static Object parse(String text, AiSchema schema) {
    final value = _decode(text, schema.type == AiType.array ? '[' : '{');
    final error = schema.validate(value);
    if (error != null) throw AiInvalidResponseException(cause: error);
    return value!;
  }

  static Object? _decode(String text, String open) {
    final body = (_fence.firstMatch(text)?.group(1) ?? text).trim();
    final start = body.indexOf(open);
    final end = body.lastIndexOf(open == '[' ? ']' : '}');
    if (start < 0 || end < start) {
      throw const AiInvalidResponseException(cause: 'no JSON found');
    }
    try {
      return jsonDecode(body.substring(start, end + 1));
    } on FormatException catch (e) {
      throw AiInvalidResponseException(cause: e);
    }
  }
}
