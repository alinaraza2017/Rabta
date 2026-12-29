import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/services/clock.dart';
import '../../../core/services/file_storage.dart';
import '../../../core/services/firebase_providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../data/firebase_document_repository.dart';
import '../data/firestore_event_repository.dart';
import '../domain/app_document.dart';
import '../domain/event.dart';
import '../domain/event_repository.dart';
import '../domain/event_usecases.dart';

final eventRepositoryProvider = Provider<EventRepository>(
  (ref) => FirestoreEventRepository(
    ref.watch(firestoreProvider),
    ref.watch(uidProvider),
  ),
);

final documentRepositoryProvider = Provider<DocumentRepository>(
  (ref) => FirebaseDocumentRepository(
    ref.watch(firestoreProvider),
    ref.watch(fileStorageProvider),
    ref.watch(uidProvider),
  ),
);

/// Observer pattern: events ordered by date.
final eventsProvider = StreamProvider<List<Event>>(
  (ref) => ref.watch(eventRepositoryProvider).watchAll(),
);

final eventProvider = Provider.autoDispose.family<AsyncValue<Event>, String>(
  (ref, id) => ref
      .watch(eventsProvider)
      .whenData(
        (all) =>
            all.where((e) => e.id == id).firstOrNull ??
            (throw const NotFoundException(
              message: 'This event no longer exists.',
            )),
      ),
);

final documentsProvider = StreamProvider.autoDispose
    .family<List<AppDocument>, String>(
      (ref, ownerId) => ref.watch(documentRepositoryProvider).watchFor(ownerId),
    );

final saveEventProvider = Provider(
  (ref) => SaveEvent(ref.watch(eventRepositoryProvider)),
);
final deleteEventProvider = Provider(
  (ref) => DeleteEvent(
    ref.watch(eventRepositoryProvider),
    ref.watch(documentRepositoryProvider),
  ),
);
final uploadDocumentProvider = Provider(
  (ref) => UploadDocument(
    ref.watch(documentRepositoryProvider),
    ref.watch(uidProvider),
    ref.watch(clockProvider),
  ),
);
