import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/collections.dart';
import '../../../core/services/firestore_collection.dart';
import '../domain/event.dart';
import '../domain/event_repository.dart';

/// Repository pattern: Firestore implementation of [EventRepository].
class FirestoreEventRepository implements EventRepository {
  FirestoreEventRepository(FirebaseFirestore db, String uid)
    : _events = FirestoreCollection(
        firestore: db,
        uid: uid,
        name: Collections.events,
        fromJson: Event.fromJson,
        toJson: (e) => e.toJson(),
        idOf: (e) => e.id,
      );

  final FirestoreCollection<Event> _events;

  @override
  Stream<List<Event>> watchAll() => _events.watch((q) => q.orderBy('date'));

  @override
  Future<List<Event>> getAll() => _events.fetch((q) => q.orderBy('date'));

  @override
  Future<Event?> get(String id) => _events.get(id);

  @override
  Future<void> save(Event event) => _events.save(event);

  @override
  Future<void> saveAll(List<Event> events) => _events.saveAll(events);

  @override
  Future<void> delete(String id) => _events.delete(id);

  @override
  Future<void> unlinkPartner(String partnerId) async {
    final linked = await _events.fetch(
      (q) => q.where('partnerIds', arrayContains: partnerId),
    );
    await _events.saveAll([
      for (final e in linked)
        e.copyWith(
          partnerIds: [
            for (final id in e.partnerIds)
              if (id != partnerId) id,
          ],
        ),
    ]);
  }
}
