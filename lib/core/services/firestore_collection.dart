import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../errors/exception_mapper.dart';
import 'logger.dart';

typedef Json = Map<String, dynamic>;
typedef QueryBuilder = Query<Json> Function(Query<Json> query);

/// How long to wait for the server before treating a write as queued.
/// Firestore applies writes to its local cache at once, but the returned
/// future only completes after the server answers, i.e. never while offline.
const _ackTimeout = Duration(seconds: 4);

/// Waits for the server to acknowledge [write], or returns once it is safely
/// queued offline. Rejections that arrive later are logged.
Future<void> commitWrite(Future<void> write) {
  final logged = write.catchError((Object e, StackTrace s) {
    appLogger.e('Firestore write rejected', error: e, stackTrace: s);
    Error.throwWithStackTrace(e, s);
  });
  return logged.timeout(_ackTimeout, onTimeout: () {});
}

/// Typed data source for one collection. Every path is built below
/// `users/{uid}`, which is what the security rules isolate.
class FirestoreCollection<T> {
  FirestoreCollection({
    required this.firestore,
    required String uid,
    required String name,
    required this.fromJson,
    required this.toJson,
    required this.idOf,
  }) : ref = firestore.collection('users').doc(uid).collection(name);

  final FirebaseFirestore firestore;
  final CollectionReference<Json> ref;
  final T Function(Json json) fromJson;
  final Json Function(T value) toJson;
  final String Function(T value) idOf;

  /// Firestore accepts at most 500 operations per batch.
  static const batchSize = 450;

  Stream<List<T>> watch([QueryBuilder? build]) => (build?.call(ref) ?? ref)
      .snapshots()
      .map((s) => _parse(s.docs))
      .mapStreamErrors();

  Stream<T?> watchOne(String id) => ref
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? fromJson(d.data()!) : null)
      .mapStreamErrors();

  Future<List<T>> fetch([QueryBuilder? build]) => mapErrors(() async {
    final snapshot = await (build?.call(ref) ?? ref).get();
    return _parse(snapshot.docs);
  });

  Future<T?> get(String id) => mapErrors(() async {
    final doc = await ref.doc(id).get();
    return doc.exists ? fromJson(doc.data()!) : null;
  });

  Future<void> save(T value) =>
      mapErrors(() => commitWrite(ref.doc(idOf(value)).set(toJson(value))));

  Future<void> delete(String id) =>
      mapErrors(() => commitWrite(ref.doc(id).delete()));

  Future<void> saveAll(List<T> values) => mapErrors(() async {
    for (var i = 0; i < values.length; i += batchSize) {
      final batch = firestore.batch();
      for (final v in values.skip(i).take(batchSize)) {
        batch.set(ref.doc(idOf(v)), toJson(v));
      }
      await commitWrite(batch.commit());
    }
  });

  /// Deletes the documents matching [build], optionally filtered by id.
  Future<int> deleteWhere({
    QueryBuilder? build,
    bool Function(String id)? idWhere,
  }) => mapErrors(() async {
    final snapshot = await (build?.call(ref) ?? ref).get();
    final refs = [
      for (final d in snapshot.docs)
        if (idWhere?.call(d.id) ?? true) d.reference,
    ];
    for (var i = 0; i < refs.length; i += batchSize) {
      final batch = firestore.batch();
      refs.skip(i).take(batchSize).forEach(batch.delete);
      await commitWrite(batch.commit());
    }
    return refs.length;
  });

  /// One corrupt document must not hide the whole list.
  List<T> _parse(List<QueryDocumentSnapshot<Json>> docs) {
    final items = <T>[];
    for (final d in docs) {
      try {
        items.add(fromJson(d.data()));
      } catch (e, s) {
        appLogger.w('Skipped ${d.reference.path}', error: e, stackTrace: s);
      }
    }
    return items;
  }
}
