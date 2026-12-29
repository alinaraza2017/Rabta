import 'dart:convert';

import '../../errors/app_exception.dart';
import '../../utils/dates.dart';
import '../../utils/stable_hash.dart';
import '../clock.dart';
import '../connectivity.dart';
import '../local_store.dart';
import 'ai_client.dart';
import 'ai_json.dart';
import 'ai_schema.dart';

/// Monthly AI usage, needed to enforce plan limits.
abstract interface class AiUsageRepository {
  Stream<int> watch(String month);
  Future<int> used(String month);
  Future<void> add(String month, int drafts);
}

/// Null when unlimited; throws [PlanLimitException] when nothing is left.
typedef AiAllowance = Future<int?> Function(int usedThisMonth);

class AiOutput<T> {
  const AiOutput(this.value, {this.fromCache = false});
  final T value;
  final bool fromCache;

  AiOutput<R> map<R>(R Function(T value) convert) =>
      AiOutput(convert(value), fromCache: fromCache);
}

/// Everything around a model call: plan limit, offline check, result cache
/// and usage counting. Use cases call this instead of [AiClient].
class AiService {
  AiService({
    required this.client,
    required this.cache,
    required this.usage,
    required this.allowance,
    required this.connectivity,
    required this.clock,
    required this.uid,
  });

  final AiClient client;
  final LocalStore cache;
  final AiUsageRepository usage;
  final AiAllowance allowance;
  final ConnectivityService connectivity;
  final Clock clock;
  final String uid;

  String get _month => Dates.monthKey(clock());

  Future<AiOutput<String>> text(String prompt, {bool refresh = false}) => _run(
    key: 'text|$prompt',
    refresh: refresh,
    produce: (_) => client.generate(prompt),
  ).then((o) => o.map((v) => v as String));

  Future<AiOutput<Map<String, dynamic>>> json(
    String prompt,
    AiSchema schema, {
    AiImage? image,
    bool refresh = false,
  }) => _run(
    key: 'json|${schema.name}|$prompt',
    keyBytes: image?.bytes,
    refresh: refresh,
    produce: (_) => client.generateJson(prompt, schema, image: image),
  ).then((o) => o.map((v) => v as Map<String, dynamic>));

  /// Runs an agent whose final answer is a list of drafts matching [schema].
  /// [goal] and [accept] receive how many drafts the plan still allows.
  Future<AiOutput<List<Map<String, dynamic>>>> agentDrafts({
    required String cacheKey,
    required int maxDrafts,
    required String Function(int limit) goal,
    required List<AgentTool> Function(int limit) tools,
    required AiSchema schema,
    required bool Function(Map<String, dynamic> draft) accept,
    bool refresh = false,
  }) =>
      _run(
        key: 'agent|$cacheKey',
        refresh: refresh,
        produce: (left) async {
          final limit = left == null || left > maxDrafts ? maxDrafts : left;
          final result = await client.runAgent(goal(limit), tools(limit));
          final drafts = (AiJson.parse(result.text, schema) as List<Object?>)
              .cast<Map<String, dynamic>>()
              .where(accept)
              .take(limit)
              .toList();
          if (drafts.isEmpty) {
            throw const AiInvalidResponseException(cause: 'no usable drafts');
          }
          return drafts;
        },
        countOf: (v) => (v as List).length,
      ).then(
        (o) => o.map((v) => (v as List<Object?>).cast<Map<String, dynamic>>()),
      );

  Future<AiOutput<Object>> _run({
    required String key,
    required bool refresh,
    required Future<Object> Function(int? draftsLeft) produce,
    List<int>? keyBytes,
    int Function(Object value)? countOf,
  }) async {
    final cacheKey = stableHash('$uid|$key', keyBytes);
    final cached = _read(cacheKey);
    if (cached != null && !refresh) return AiOutput(cached, fromCache: true);
    try {
      final left = await allowance(await usage.used(_month));
      if (!await connectivity.isOnline) throw const NetworkException();
      final value = await produce(left);
      await cache.write(cacheKey, jsonEncode(value));
      await usage.add(_month, countOf?.call(value) ?? 1);
      return AiOutput(value);
    } on PlanLimitException {
      rethrow;
    } on AppException {
      // Fall back to the last good answer for the same input.
      if (cached != null) return AiOutput(cached, fromCache: true);
      rethrow;
    }
  }

  Object? _read(String key) {
    final raw = cache.read(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null; // A damaged cache entry counts as a miss.
    }
  }
}
