import '../../../core/constants/file_types.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/errors/result.dart';
import '../../../core/services/clock.dart';
import '../../../core/utils/ids.dart';
import '../../../core/utils/validators.dart';
import 'app_document.dart';
import 'event.dart';
import 'event_repository.dart';

class SaveEvent {
  const SaveEvent(this._repo);
  final EventRepository _repo;

  Future<Result<void>> call(Event event) => Result.guard(() {
    final error =
        Validators.name(event.title, field: 'Title', max: 120) ??
        Validators.maxLength(event.venue, 120, field: 'Venue') ??
        Validators.maxLength(event.description, 2000, field: 'Description') ??
        (event.budget < 0 ? 'Budget cannot be negative' : null);
    if (error != null) throw ValidationException(error);
    return _repo.save(event);
  });
}

/// Files go first: metadata without a file would be a broken link.
class DeleteEvent {
  const DeleteEvent(this._repo, this._documents);
  final EventRepository _repo;
  final DocumentRepository _documents;

  Future<Result<void>> call(String id) => Result.guard(() async {
    await _documents.deleteAllFor(id);
    await _repo.delete(id);
  });
}

class UploadDocument {
  const UploadDocument(this._repo, this._uid, this._clock);
  final DocumentRepository _repo;
  final String _uid;
  final Clock _clock;

  Future<Result<AppDocument>> call({
    required DocumentOwner ownerType,
    required String ownerId,
    required String name,
    required List<int> bytes,
  }) => Result.guard(() async {
    if (!isAllowedFile(name)) {
      throw const ValidationException('Only PDF, XLSX and images are allowed.');
    }
    if (bytes.isEmpty) throw const ValidationException('The file is empty.');
    if (bytes.length > maxUploadBytes) {
      throw const ValidationException('Files can be at most 10 MB.');
    }
    final id = newId();
    final document = AppDocument(
      id: id,
      name: name,
      ownerType: ownerType,
      ownerId: ownerId,
      // The user's file name never becomes part of the path.
      storagePath: 'users/$_uid/documents/$id.${extensionOf(name)}',
      size: bytes.length,
      uploadedAt: _clock(),
    );
    await _repo.upload(document, bytes);
    return document;
  });
}
