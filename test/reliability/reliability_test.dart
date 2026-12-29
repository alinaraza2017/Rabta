import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabta/core/errors/app_exception.dart';
import 'package:rabta/core/services/firestore_collection.dart';
import 'package:rabta/core/widgets/state_views.dart';
import 'package:rabta/features/messaging/domain/messaging_usecases.dart';
import 'package:rabta/features/partners/domain/partner.dart';
import 'package:rabta/features/partners/presentation/partner_providers.dart';
import 'package:rabta/features/pipeline/domain/stage_id.dart';

import '../helpers/app_harness.dart';
import '../helpers/fakes.dart';
import '../helpers/harness.dart';

void main() {
  group('the agent screen survives', () {
    final failures = <String, (Object, String)>{
      'timeout': (const AiTimeoutException(), 'took too long'),
      'quota': (const AiQuotaException(), 'busy'),
      'bad output': (const AiInvalidResponseException(), 'unusable'),
      'an unexpected crash': (StateError('boom'), 'Something went wrong'),
    };
    failures.forEach((name, failure) {
      testWidgets('$name, and Retry recovers', (tester) async {
        final h = AppHarness();
        await h.saveProfile();
        await h.db
            .doc('users/u1/partners/a')
            .set(
              partner(
                'a',
                stage: StageId.contacted,
                nextFollowUpAt: testNow,
              ).toJson(),
            );
        h.ai.error = failure.$1;
        await h.pump(tester, size: const Size(411, 891));
        await tapVisible(tester, find.text('Follow-ups'));
        await tapVisible(tester, find.byKey(const Key('run_agent')));
        expect(find.byType(ErrorView), findsOneWidget);
        expect(find.textContaining(failure.$2), findsOneWidget);
        expect(tester.takeException(), isNull);

        h.ai.error = null;
        await tapVisible(tester, find.text('Retry'));
        expect(find.byKey(const Key('suggestion_a')), findsOneWidget);
      });
    });

    testWidgets('being offline', (tester) async {
      final h = AppHarness();
      await h.saveProfile();
      await h.db
          .doc('users/u1/partners/a')
          .set(partner('a', nextFollowUpAt: testNow).toJson());
      h.connectivity.online = false;
      await h.pump(tester, size: const Size(411, 891));
      await tapVisible(tester, find.text('Follow-ups'));
      await tapVisible(tester, find.byKey(const Key('run_agent')));
      expect(find.textContaining('No internet'), findsOneWidget);
      expect(h.ai.prompts, isEmpty);
    });
  });

  testWidgets('a failing partner stream shows ErrorView, Retry reloads', (
    tester,
  ) async {
    final h = AppHarness();
    await h.saveProfile();
    var failing = true;
    h.extraOverrides.add(
      partnersProvider.overrideWith(
        (_) => failing
            ? Stream<List<Partner>>.error(const NetworkException())
            : Stream.value([partner('a')]),
      ),
    );
    await h.pump(tester, size: const Size(411, 891));
    expect(find.byType(ErrorView), findsOneWidget);
    failing = false;
    await tapVisible(tester, find.text('Retry').first);
    expect(find.bySemanticsLabel('Total partners: 1'), findsOneWidget);
  });

  group('AI result cache', () {
    late Harness h;
    late WritePitch pitch;
    setUp(() {
      h = Harness();
      pitch = WritePitch(h.ai, () async => Harness.profileValue);
    });

    for (final error in <Object>[
      const AiTimeoutException(),
      const AiQuotaException(),
      const NetworkException(),
    ]) {
      test('${error.runtimeType} falls back to the last good answer', () async {
        h.client.text = 'Good draft';
        await pitch(partner: partner('a'));
        h.client.error = error;
        final r = (await pitch(
          partner: partner('a'),
          refresh: true,
        )).getOrThrow();
        expect((r.value, r.fromCache), ('Good draft', true));
        expect(await h.used, 1);
      });
    }

    test('without a cached answer the error is returned', () async {
      h.client.error = const AiQuotaException();
      final r = await pitch(partner: partner('a'));
      expect(r.errorOrNull, isA<AiQuotaException>());
      expect(await h.used, 0);
    });

    test('different partners never share an answer', () async {
      await pitch(partner: partner('a', name: 'One'));
      final r = (await pitch(partner: partner('b', name: 'Two'))).getOrThrow();
      expect(r.fromCache, isFalse);
    });
  });

  test('an offline write returns instead of hanging', () async {
    // Firestore only completes a write once the server has answered.
    final never = Completer<void>().future;
    await commitWrite(never).timeout(const Duration(seconds: 6));
  });
}
