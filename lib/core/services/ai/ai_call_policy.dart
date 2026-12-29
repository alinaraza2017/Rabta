import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';

import '../../errors/app_exception.dart';
import '../../errors/exception_mapper.dart';

/// Every model request gets a 20 second timeout and one retry with backoff.
class AiCallPolicy {
  const AiCallPolicy({
    this.timeout = const Duration(seconds: 20),
    this.backoff = const Duration(seconds: 1),
    this.retries = 1,
  });

  final Duration timeout;
  final Duration backoff;
  final int retries;

  Future<T> run<T>(Future<T> Function() request) async {
    for (var attempt = 0; ; attempt++) {
      try {
        return await request().timeout(timeout);
      } catch (e, s) {
        if (attempt < retries && _isTransient(e)) {
          await Future<void>.delayed(backoff * (attempt + 1));
          continue;
        }
        final mapped = e is TimeoutException
            ? AiTimeoutException(cause: e)
            : mapException(e);
        Error.throwWithStackTrace(mapped, s);
      }
    }
  }

  /// A used-up quota or a bad key will not fix itself within a second.
  static bool _isTransient(Object e) => switch (e) {
    QuotaExceeded() ||
    InvalidApiKey() ||
    ServiceApiNotEnabled() ||
    UnsupportedUserLocation() => false,
    _ => true,
  };
}
