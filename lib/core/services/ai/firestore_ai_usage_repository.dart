import 'package:cloud_firestore/cloud_firestore.dart';

import '../../constants/collections.dart';
import '../../errors/exception_mapper.dart';
import '../firestore_collection.dart';
import 'ai_service.dart';

/// One counter document per month: `users/{uid}/usage/{yyyy-MM}`.
class FirestoreAiUsageRepository implements AiUsageRepository {
  const FirestoreAiUsageRepository(this._db, this._uid);
  final FirebaseFirestore _db;
  final String _uid;

  static const _field = 'aiDrafts';

  DocumentReference<Json> _doc(String month) => _db
      .collection('users')
      .doc(_uid)
      .collection(Collections.usage)
      .doc(month);

  static int _count(DocumentSnapshot<Json> d) =>
      (d.data()?[_field] as num?)?.toInt() ?? 0;

  @override
  Stream<int> watch(String month) =>
      _doc(month).snapshots().map(_count).mapStreamErrors();

  @override
  Future<int> used(String month) =>
      mapErrors(() async => _count(await _doc(month).get()));

  @override
  Future<void> add(String month, int drafts) => mapErrors(
    () => commitWrite(
      _doc(month)
          .set({_field: FieldValue.increment(drafts)}, SetOptions(merge: true)),
    ),
  );
}
