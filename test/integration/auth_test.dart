import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rabta/core/errors/app_exception.dart';
import 'package:rabta/features/auth/data/firebase_auth_repository.dart';
import 'package:rabta/features/auth/data/firestore_profile_repository.dart';
import 'package:rabta/features/auth/domain/auth_repository.dart';
import 'package:rabta/features/auth/domain/auth_usecases.dart';

class _MockAuth extends Mock implements FirebaseAuth {}

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  test('sign up stores the profile under the new uid', () async {
    final db = FakeFirebaseFirestore();
    final auth = MockFirebaseAuth();
    final profiles = FirestoreProfileRepository(db);
    final result = await SignUp(FirebaseAuthRepository(auth), profiles)(
      email: ' ali@rabta.pk ',
      password: 'password1',
      name: 'Ali',
      organisation: 'GDG Lahore',
      niche: 'Tech',
      city: 'Lahore',
    );
    expect(result.isSuccess, isTrue);
    final profile = await profiles.get(auth.currentUser!.uid);
    expect(profile?.organisation, 'GDG Lahore');
    expect(profile?.email, 'ali@rabta.pk');
  });

  test('invalid input never reaches Firebase', () async {
    final repo = _MockAuthRepository();
    final result = await LogIn(repo)('not-an-email', 'x');
    expect(result.errorOrNull, isA<ValidationException>());
    verifyZeroInteractions(repo);
  });

  test('wrong password maps to a friendly AuthException', () async {
    final auth = _MockAuth();
    when(
      () => auth.signInWithEmailAndPassword(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(FirebaseAuthException(code: 'wrong-password'));
    final result = await LogIn(FirebaseAuthRepository(auth))('a@b.pk', 'nope');
    expect(result.errorOrNull, isA<AuthException>());
    expect(result.errorOrNull!.message, contains('incorrect'));
  });

  test('deleting an account with a wrong password deletes no data', () async {
    final db = FakeFirebaseFirestore();
    await db.doc('users/u1/partners/p1').set({'id': 'p1'});
    final repo = _MockAuthRepository();
    when(() => repo.reauthenticate(any()))
        .thenThrow(const AuthException('Email or password is incorrect.'));
    final result = await DeleteAccount(
      repo,
      FirestoreProfileRepository(db),
      () async {},
    )('u1', 'bad');
    expect(result.isSuccess, isFalse);
    expect((await db.doc('users/u1/partners/p1').get()).exists, isTrue);
    verifyNever(repo.deleteUser);
  });

  test('deleteAllData removes only that user', () async {
    final db = FakeFirebaseFirestore();
    await db.doc('users/u1/partners/p1').set({'id': 'p1'});
    await db.doc('users/u2/partners/p1').set({'id': 'p1'});
    await FirestoreProfileRepository(db).deleteAllData('u1');
    expect((await db.doc('users/u1/partners/p1').get()).exists, isFalse);
    expect((await db.doc('users/u2/partners/p1').get()).exists, isTrue);
  });
}
