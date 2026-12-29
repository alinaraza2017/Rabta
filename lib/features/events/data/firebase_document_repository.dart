import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/collections.dart';
import '../../../core/constants/file_types.dart';
import '../../../core/services/file_storage.dart';
import '../../../core/services/firestore_collection.dart';
import '../domain/app_document.dart';
import '../domain/event_repository.dart';

/// Repository pattern: files in Storage, metadata in Firestore.
class FirebaseDocumentRepository implements DocumentRepository {
  FirebaseDocumentRepository(FirebaseFirestore db, this._storage, String uid)
    : _documents = FirestoreCollection(
        firestore: db,
        uid: uid,
        name: Collections.documents,
        fromJson: AppDocument.fromJson,
        toJson: (d) => d.toJson(),
        idOf: (d) => d.id,
      );

  final FileStorage _storage;
  final FirestoreCollection<AppDocument> _documents;

  @override
  Stream<List<AppDocument>> watchFor(String ownerId) => _documents
      .watch((q) => q.where('ownerId', isEqualTo: ownerId))
      .map((d) => d..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt)));

  @override
  Future<void> upload(AppDocument document, List<int> bytes) async {
    await _storage.upload(
      document.storagePath,
      Uint8List.fromList(bytes),
      contentTypeOf(document.name),
    );
    await _documents.save(document);
  }

  @override
  Future<Uri> downloadUrl(AppDocument document) =>
      _storage.downloadUrl(document.storagePath);

  @override
  Future<void> delete(AppDocument document) async {
    await _storage.delete(document.storagePath);
    await _documents.delete(document.id);
  }

  @override
  Future<void> deleteAllFor(String ownerId) async {
    final owned = await _documents.fetch(
      (q) => q.where('ownerId', isEqualTo: ownerId),
    );
    for (final d in owned) {
      await delete(d);
    }
  }
}
