import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabta/core/dev/demo_data.dart';
import 'package:rabta/core/dev/demo_seeder.dart';
import 'package:rabta/features/mou/domain/mou.dart';
import 'package:rabta/features/partners/domain/partner_usecases.dart';

import '../helpers/fakes.dart';

void main() {
  test('demo data has the promised volume and is valid', () {
    final d = DemoData(testNow);
    expect(d.partners, hasLength(150));
    expect(d.interactions, hasLength(600));
    expect(d.events, hasLength(12));
    expect(d.mous, hasLength(20));
    expect(d.tasks, hasLength(40));
    expect(d.partners.map(validatePartner).nonNulls, isEmpty);
    expect(d.partners.map((p) => p.stage).toSet(), hasLength(7));
    expect(d.events.first.date.isBefore(testNow), isTrue);
    expect(d.events.last.date.isAfter(testNow), isTrue);
    expect(d.mous.map((m) => m.status).toSet(), MouStatus.values.toSet());
  });

  test('clearing removes seeded items only', () async {
    final db = FakeFirebaseFirestore();
    final seeder = DemoSeeder(db, 'u1', () => testNow);
    await db.doc('users/u1/partners/mine').set(partner('mine').toJson());
    await seeder.seed();
    final partners = db.collection('users/u1/partners');
    expect((await partners.get()).size, 151);
    await seeder.clear();
    expect((await partners.get()).docs.single.id, 'mine');
    expect((await db.collection('users/u1/interactions').get()).size, 0);
  });
}
