import 'dart:typed_data';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabta/core/constants/file_types.dart';
import 'package:rabta/core/errors/app_exception.dart';
import 'package:rabta/features/events/data/firebase_document_repository.dart';
import 'package:rabta/features/events/domain/app_document.dart';
import 'package:rabta/features/events/domain/event_usecases.dart';

import '../helpers/app_harness.dart';
import '../helpers/fakes.dart';

class _FailingStorage extends FakeStorage {
  @override
  Future<void> upload(String path, Uint8List bytes, String type) =>
      throw const NetworkException();
}

void main() {
  late FakeStorage storage;
  late FirebaseDocumentRepository repo;
  late UploadDocument upload;

  void use(FakeStorage s) {
    storage = s;
    repo = FirebaseDocumentRepository(FakeFirebaseFirestore(), s, 'u1');
    upload = UploadDocument(repo, 'u1', () => testNow);
  }

  setUp(() => use(FakeStorage()));

  for (final owner in DocumentOwner.values) {
    test('uploads a file for a ${owner.name}', () async {
      final doc = (await upload(
        ownerType: owner,
        ownerId: 'o1',
        name: '../My plan.pdf',
        bytes: [1, 2],
      )).getOrThrow();
      expect(doc.storagePath, 'users/u1/documents/${doc.id}.pdf');
      expect(storage.files.keys, [doc.storagePath]);
      expect(await repo.watchFor('o1').first, [doc]);
      expect(await repo.watchFor('other').first, isEmpty);
    });
  }

  final rejected = <String, (String, int)>{
    'a wrong type': ('virus.exe', 1),
    'an empty file': ('a.pdf', 0),
    'a file over 10 MB': ('a.pdf', maxUploadBytes + 1),
  };
  rejected.forEach((name, file) {
    test('rejects $name before uploading', () async {
      final r = await upload(
        ownerType: DocumentOwner.event,
        ownerId: 'o1',
        name: file.$1,
        bytes: Uint8List(file.$2),
      );
      expect(r.errorOrNull, isA<ValidationException>());
      expect(storage.files, isEmpty);
    });
  });

  test('a failed upload leaves no broken entry', () async {
    use(_FailingStorage());
    final r = await upload(
      ownerType: DocumentOwner.partner,
      ownerId: 'o1',
      name: 'a.pdf',
      bytes: [1],
    );
    expect(r.errorOrNull, isA<NetworkException>());
    expect(await repo.watchFor('o1').first, isEmpty);
  });

  test('deleting an owner removes only its files', () async {
    for (final id in ['o1', 'o1', 'o2']) {
      await upload(
        ownerType: DocumentOwner.event,
        ownerId: id,
        name: 'a.pdf',
        bytes: [1],
      );
    }
    await repo.deleteAllFor('o1');
    expect(storage.files, hasLength(1));
    expect(await repo.watchFor('o2').first, hasLength(1));
  });
}
