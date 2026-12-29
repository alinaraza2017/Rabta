import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/collections.dart';
import '../../../core/services/firestore_collection.dart';
import '../domain/mou.dart';
import '../domain/mou_repository.dart';

/// Repository pattern: Firestore implementation of [MouRepository].
class FirestoreMouRepository implements MouRepository {
  FirestoreMouRepository(FirebaseFirestore db, String uid)
    : _mous = FirestoreCollection(
        firestore: db,
        uid: uid,
        name: Collections.mous,
        fromJson: Mou.fromJson,
        toJson: (m) => m.toJson(),
        idOf: (m) => m.id,
      );

  final FirestoreCollection<Mou> _mous;

  @override
  Stream<List<Mou>> watchAll() =>
      _mous.watch((q) => q.orderBy('createdAt', descending: true));

  @override
  Future<Mou?> get(String id) => _mous.get(id);

  @override
  Future<void> save(Mou mou) => _mous.save(mou);

  @override
  Future<void> saveAll(List<Mou> mous) => _mous.saveAll(mous);

  @override
  Future<void> delete(String id) => _mous.delete(id);
}
