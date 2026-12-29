import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/collections.dart';
import '../../../core/errors/exception_mapper.dart';
import '../../../core/services/firestore_collection.dart';
import '../domain/interaction.dart';
import '../domain/partner.dart';
import '../domain/partner_repository.dart';

/// Repository pattern: Firestore implementation of [PartnerRepository].
class FirestorePartnerRepository implements PartnerRepository {
  FirestorePartnerRepository(FirebaseFirestore db, String uid)
    : _partners = FirestoreCollection(
        firestore: db,
        uid: uid,
        name: Collections.partners,
        fromJson: Partner.fromJson,
        toJson: (p) => p.toJson(),
        idOf: (p) => p.id,
      ),
      _interactions = FirestoreCollection(
        firestore: db,
        uid: uid,
        name: Collections.interactions,
        fromJson: Interaction.fromJson,
        toJson: (i) => i.toJson(),
        idOf: (i) => i.id,
      );

  final FirestoreCollection<Partner> _partners;
  final FirestoreCollection<Interaction> _interactions;

  @override
  Stream<List<Partner>> watchAll() => _partners.watch((q) => q.orderBy('name'));

  @override
  Future<List<Partner>> getAll() => _partners.fetch();

  @override
  Future<Partner?> get(String id) => _partners.get(id);

  /// Counts locally readable documents so the plan limit also works offline.
  @override
  Future<int> count() =>
      mapErrors(() async => (await _partners.ref.get()).size);

  @override
  Future<void> save(Partner partner) => _partners.save(partner);

  @override
  Future<void> saveAll(List<Partner> partners) => _partners.saveAll(partners);

  @override
  Future<void> delete(String id) async {
    await _interactions.deleteWhere(
      build: (q) => q.where('partnerId', isEqualTo: id),
    );
    await _partners.delete(id);
  }

  Query<Json> _of(Query<Json> q, String partnerId, int limit) => q
      .where('partnerId', isEqualTo: partnerId)
      .orderBy('date', descending: true)
      .limit(limit);

  @override
  Stream<List<Interaction>> watchInteractions(
    String partnerId, {
    int limit = 30,
  }) => _interactions.watch((q) => _of(q, partnerId, limit));

  @override
  Stream<List<Interaction>> watchRecentInteractions({int limit = 10}) =>
      _interactions.watch(
        (q) => q.orderBy('date', descending: true).limit(limit),
      );

  @override
  Future<List<Interaction>> history(String partnerId, {int limit = 10}) =>
      _interactions.fetch((q) => _of(q, partnerId, limit));

  @override
  Future<void> logInteraction(Partner updated, Interaction interaction) =>
      mapErrors(() {
        final batch = _partners.firestore.batch()
          ..set(_partners.ref.doc(updated.id), updated.toJson())
          ..set(_interactions.ref.doc(interaction.id), interaction.toJson());
        return commitWrite(batch.commit());
      });
}
