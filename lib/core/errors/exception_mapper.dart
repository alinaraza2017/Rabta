import 'dart:async';
import 'dart:io';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'app_exception.dart';

/// Single place where SDK errors become [AppException]s.
AppException mapException(Object error) => switch (error) {
  final AppException e => e,
  FirebaseAuthException(code: 'network-request-failed') => NetworkException(
    cause: error,
  ),
  final FirebaseAuthException e => AuthException.fromCode(e.code, cause: e),
  final FirebaseException e => _mapFirebase(e),
  QuotaExceeded() => AiQuotaException(cause: error),
  InvalidApiKey() || ServiceApiNotEnabled() => PermissionDeniedException(
    message: 'AI is not enabled for this Firebase project yet.',
    cause: error,
  ),
  ServerException() => AiQuotaException(cause: error),
  FirebaseAIException() ||
  FirebaseAISdkException() => AiInvalidResponseException(cause: error),
  TimeoutException() => NetworkException(
    message: 'The connection timed out. Please retry.',
    cause: error,
  ),
  SocketException() || HttpException() => NetworkException(cause: error),
  FormatException() => ValidationException(
    'The data has an unexpected format.',
    cause: error,
  ),
  _ => UnknownException(cause: error),
};

AppException _mapFirebase(FirebaseException e) {
  if (e.plugin == 'firebase_storage') {
    return switch (e.code) {
      'unauthorized' ||
      'unauthenticated' => PermissionDeniedException(cause: e),
      'object-not-found' => NotFoundException(cause: e),
      'retry-limit-exceeded' => NetworkException(cause: e),
      _ => StorageException(cause: e),
    };
  }
  return switch (e.code) {
    'permission-denied' ||
    'unauthenticated' => PermissionDeniedException(cause: e),
    'not-found' => NotFoundException(cause: e),
    'unavailable' ||
    'deadline-exceeded' ||
    'network-request-failed' => NetworkException(cause: e),
    _ => UnknownException(cause: e),
  };
}

/// Runs a data-layer call and rethrows any failure as an [AppException].
Future<T> mapErrors<T>(Future<T> Function() body) async {
  try {
    return await body();
  } catch (e, s) {
    Error.throwWithStackTrace(mapException(e), s);
  }
}

extension MapStreamErrors<T> on Stream<T> {
  Stream<T> mapStreamErrors() => handleError(
    (Object e, StackTrace s) => Error.throwWithStackTrace(mapException(e), s),
  );
}
