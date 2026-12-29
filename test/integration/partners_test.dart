import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabta/core/errors/app_exception.dart';
import 'package:rabta/features/partners/data/firestore_partner_repository.dart';
import 'package:rabta/features/partners/domain/interaction.dart';
import 'package:rabta/features/partners/domain/partner_usecases.dart';
import 'package:rabta/features/pipeline/domain/stage_id.dart';
import 'package:rabta/features/plans/domain/plan.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeFirebaseFirestore db;
  late FirestorePartnerRepository repo;
  late LogInteraction log;

  setUp(() {
    db = FakeFirebaseFirestore();
    repo = FirestorePartnerRepository(db, 'u1');
    log = LogInteraction(repo, () => testNow);
  });

  test('CRUD round trip keeps every field', () async {
    final p = partner(
      'a',
      stage: StageId.negotiating,
      tags: ['vip'],
      lastContactAt: testNow,
      nextFollowUpAt: testNow,
    );
    await repo.save(p);
    expect(await repo.get('a'), p);
    expect(await repo.watchAll().first, [p]);
    await repo.delete('a');
    expect(await repo.get('a'), isNull);
  });

  test('users only see their own partners', () async {
    await repo.save(partner('a'));
    expect(await FirestorePartnerRepository(db, 'u2').getAll(), isEmpty);
  });

  test('a corrupt document does not hide the others', () async {
    await repo.save(partner('a'));
    await db.doc('users/u1/partners/bad').set({'name': 'zzz'});
    expect((await repo.watchAll().first).map((p) => p.id), ['a']);
  });

  test('create enforces validation and the plan limit', () async {
    final create = CreatePartner(repo, () async => Plan.free);
    final invalid = await create(partner('x', phone: '123'));
    expect(invalid.errorOrNull, isA<ValidationException>());

    await repo.saveAll([for (var i = 0; i < 25; i++) partner('p$i')]);
    final blocked = await create(partner('x'));
    expect(blocked.errorOrNull, isA<PlanLimitException>());

    final pro = await CreatePartner(repo, () async => Plan.pro)(partner('x'));
    expect(pro.isSuccess, isTrue);
  });

  group('log interaction', () {
    test('first message moves to Contacted and schedules 3 days out', () async {
      await repo.save(partner('a'));
      final day = DateTime(2026, 5, 7);
      final r = await log(
        partnerId: 'a',
        channel: Channel.whatsapp,
        date: day,
        note: 'Hi',
      );
      expect(r.isSuccess, isTrue);
      final saved = (await repo.get('a'))!;
      expect(saved.stage, StageId.contacted);
      expect(saved.lastContactAt, day);
      expect(saved.nextFollowUpAt, DateTime(2026, 5, 10));
      expect(saved.isDue(testNow), isTrue);
      expect((await repo.history('a')).single.note, 'Hi');
    });

    test('a reply moves to Replied and schedules 2 days out', () async {
      await repo.save(partner('a', stage: StageId.contacted));
      await log(
        partnerId: 'a',
        channel: Channel.email,
        date: testNow,
        direction: Direction.inbound,
      );
      final saved = (await repo.get('a'))!;
      expect(saved.stage, StageId.replied);
      expect(saved.lastReplyAt, testNow);
      expect(saved.nextFollowUpAt, DateTime(2026, 5, 13, 10));
    });

    test('back-dated notes never move lastContactAt backwards', () async {
      await repo.save(
        partner('a', stage: StageId.negotiating, lastContactAt: testNow),
      );
      await log(
        partnerId: 'a',
        channel: Channel.call,
        date: DateTime(2026, 5, 1),
      );
      expect((await repo.get('a'))!.lastContactAt, testNow);
    });

    test('future dates and unknown partners are rejected', () async {
      await repo.save(partner('a'));
      final future = await log(
        partnerId: 'a',
        channel: Channel.call,
        date: DateTime(2026, 5, 12),
      );
      expect(future.errorOrNull, isA<ValidationException>());
      final missing = await log(
        partnerId: 'nope',
        channel: Channel.call,
        date: testNow,
      );
      expect(missing.errorOrNull, isA<NotFoundException>());
    });

    test('timeline is newest first and limited', () async {
      await repo.save(partner('a'));
      for (var d = 1; d <= 5; d++) {
        await log(
          partnerId: 'a',
          channel: Channel.call,
          date: DateTime(2026, 5, d),
        );
      }
      final page = await repo.watchInteractions('a', limit: 3).first;
      expect(page.map((i) => i.date.day), [5, 4, 3]);
    });

    test('deleting a partner deletes its interactions', () async {
      await repo.save(partner('a'));
      await log(partnerId: 'a', channel: Channel.call, date: testNow);
      await repo.delete('a');
      expect(await repo.history('a'), isEmpty);
    });
  });

  group('change stage', () {
    test('valid move is saved and clears closed follow-ups', () async {
      final change = ChangeStage(repo, () => testNow);
      await repo.save(
        partner('a', stage: StageId.negotiating, nextFollowUpAt: testNow),
      );
      final r = await change('a', StageId.mouSigned);
      expect(r.valueOrNull?.stage, StageId.mouSigned);
      expect((await repo.get('a'))!.nextFollowUpAt, isNull);
    });

    test('invalid move is rejected and nothing is saved', () async {
      final change = ChangeStage(repo, () => testNow);
      await repo.save(partner('a'));
      final r = await change('a', StageId.delivered);
      expect(r.errorOrNull, isA<InvalidStageTransitionException>());
      expect((await repo.get('a'))!.stage, StageId.toContact);
    });
  });
}
