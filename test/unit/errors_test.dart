import 'dart:async';
import 'dart:io';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabta/core/errors/app_exception.dart';
import 'package:rabta/core/errors/exception_mapper.dart';
import 'package:rabta/core/errors/result.dart';

void main() {
  group('mapException', () {
    FirebaseException fire(String code, [String plugin = 'cloud_firestore']) =>
        FirebaseException(plugin: plugin, code: code);

    final cases = <(String, Object, Matcher)>[
      (
        'permission',
        fire('permission-denied'),
        isA<PermissionDeniedException>(),
      ),
      ('not found', fire('not-found'), isA<NotFoundException>()),
      ('unavailable', fire('unavailable'), isA<NetworkException>()),
      ('other firestore', fire('internal'), isA<UnknownException>()),
      (
        'storage',
        fire('quota-exceeded', 'firebase_storage'),
        isA<StorageException>(),
      ),
      (
        'storage auth',
        fire('unauthorized', 'firebase_storage'),
        isA<PermissionDeniedException>(),
      ),
      ('socket', const SocketException('x'), isA<NetworkException>()),
      ('timeout', TimeoutException('x'), isA<NetworkException>()),
      ('format', const FormatException('x'), isA<ValidationException>()),
      ('ai quota', QuotaExceeded('x'), isA<AiQuotaException>()),
      ('ai server', ServerException('x'), isA<AiQuotaException>()),
      ('ai key', InvalidApiKey('x'), isA<PermissionDeniedException>()),
      ('ai other', FirebaseAIException('x'), isA<AiInvalidResponseException>()),
      ('unknown', StateError('x'), isA<UnknownException>()),
      ('own', const AiTimeoutException(), isA<AiTimeoutException>()),
      (
        'auth network',
        FirebaseAuthException(code: 'network-request-failed'),
        isA<NetworkException>(),
      ),
    ];
    for (final (name, error, matcher) in cases) {
      test(name, () => expect(mapException(error), matcher));
    }

    test('auth codes become friendly messages', () {
      String message(String code) =>
          mapException(FirebaseAuthException(code: code)).message;
      expect(message('wrong-password'), contains('incorrect'));
      expect(message('email-already-in-use'), contains('already exists'));
      expect(message('weak-password'), contains('stronger'));
    });

    test('messages never leak the technical cause', () {
      final e = mapException(StateError('secret internals'));
      expect(e.message, isNot(contains('secret')));
      expect(e.toString(), contains('secret'));
    });
  });

  group('Result', () {
    test('guard wraps values and errors', () async {
      final ok = await Result.guard(() async => 7);
      expect(ok.valueOrNull, 7);
      expect(ok.isSuccess, isTrue);

      final bad = await Result.guard<int>(
        () async => throw const SocketException('x'),
      );
      expect(bad.errorOrNull, isA<NetworkException>());
      expect(bad.when(success: (_) => 'ok', failure: (e) => 'bad'), 'bad');
      expect(bad.getOrThrow, throwsA(isA<NetworkException>()));
    });

    test('guard catches synchronous throws', () async {
      final r = await Result.guard<int>(() => throw StateError('x'));
      expect(r.errorOrNull, isA<UnknownException>());
    });
  });

  test('stream errors are mapped', () {
    final stream = Stream<int>.error(
      FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
    ).mapStreamErrors();
    expect(stream, emitsError(isA<NetworkException>()));
  });
}
