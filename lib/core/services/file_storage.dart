import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/exception_mapper.dart';

abstract interface class FileStorage {
  Future<void> upload(String path, Uint8List bytes, String contentType);
  Future<Uri> downloadUrl(String path);
  Future<void> delete(String path);
}

class FirebaseFileStorage implements FileStorage {
  FirebaseFileStorage(this._storage) {
    // The SDK default retries for ten minutes before reporting "offline".
    const limit = Duration(seconds: 30);
    _storage
      ..setMaxUploadRetryTime(limit)
      ..setMaxOperationRetryTime(limit);
  }

  final FirebaseStorage _storage;

  @override
  Future<void> upload(String path, Uint8List bytes, String contentType) =>
      mapErrors(
        () async => _storage
            .ref(path)
            .putData(bytes, SettableMetadata(contentType: contentType)),
      );

  @override
  Future<Uri> downloadUrl(String path) => mapErrors(
    () async => Uri.parse(await _storage.ref(path).getDownloadURL()),
  );

  @override
  Future<void> delete(String path) => mapErrors(() async {
    try {
      await _storage.ref(path).delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') rethrow; // Already gone is fine.
    }
  });
}

final fileStorageProvider = Provider<FileStorage>(
  (_) => FirebaseFileStorage(FirebaseStorage.instance),
);
