import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/collections.dart';
import '../../../core/errors/exception_mapper.dart';
import '../../../core/services/firestore_collection.dart';
import '../domain/auth_repository.dart';
import '../domain/user_profile.dart';

/// Repository pattern: profile stored in the `users/{uid}` document itself.
class FirestoreProfileRepository implements ProfileRepository {
  const FirestoreProfileRepository(this._db);
  final FirebaseFirestore _db;

  DocumentReference<Json> _doc(String uid) => _db.collection('users').doc(uid);

  @override
  Stream<UserProfile?> watch(String uid) =>
      _doc(uid)
          .snapshots()
          .map((d) => d.exists ? UserProfile.fromJson(d.data()!) : null)
          .mapStreamErrors();

  @override
  Future<UserProfile?> get(String uid) => mapErrors(() async {
    final doc = await _doc(uid).get();
    return doc.exists ? UserProfile.fromJson(doc.data()!) : null;
  });

  @override
  Future<void> save(UserProfile profile) =>
      mapErrors(() => commitWrite(_doc(profile.uid).set(profile.toJson())));

  @override
  Future<void> deleteAllData(String uid) => mapErrors(() async {
    for (final name in Collections.all) {
      final docs = (await _doc(uid).collection(name).get()).docs;
      for (var i = 0; i < docs.length; i += FirestoreCollection.batchSize) {
        final batch = _db.batch();
        for (final d in docs.skip(i).take(FirestoreCollection.batchSize)) {
          batch.delete(d.reference);
        }
        await commitWrite(batch.commit());
      }
    }
    await commitWrite(_doc(uid).delete());
  });
}
