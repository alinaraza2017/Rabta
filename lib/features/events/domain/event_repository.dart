import 'app_document.dart';
import 'event.dart';

/// Repository pattern: events.
abstract interface class EventRepository {
  Stream<List<Event>> watchAll();
  Future<List<Event>> getAll();
  Future<Event?> get(String id);
  Future<void> save(Event event);
  Future<void> saveAll(List<Event> events);
  Future<void> delete(String id);

  /// Removes a deleted partner from every event that links it.
  Future<void> unlinkPartner(String partnerId);
}

/// Repository pattern: uploaded files and their metadata.
abstract interface class DocumentRepository {
  Stream<List<AppDocument>> watchFor(String ownerId);
  Future<void> upload(AppDocument document, List<int> bytes);
  Future<Uri> downloadUrl(AppDocument document);
  Future<void> delete(AppDocument document);
  Future<void> deleteAllFor(String ownerId);
}
