import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/errors/exception_mapper.dart';
import '../domain/auth_repository.dart';
import '../domain/user_profile.dart';

/// Repository pattern: Firebase implementation of [AuthRepository].
class FirebaseAuthRepository implements AuthRepository {
  const FirebaseAuthRepository(this._auth);
  final FirebaseAuth _auth;

  AppUser _toUser(User user) => (uid: user.uid, email: user.email ?? '');

  User get _current =>
      _auth.currentUser ??
      (throw const AuthException('Please log in to continue.'));

  @override
  Stream<AppUser?> watchUser() => _auth
      .authStateChanges()
      .map((u) => u == null ? null : _toUser(u))
      .mapStreamErrors();

  @override
  Future<AppUser> signUp(String email, String password) => mapErrors(() async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _toUser(credential.user!);
  });

  @override
  Future<AppUser> logIn(String email, String password) => mapErrors(() async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _toUser(credential.user!);
  });

  @override
  Future<void> logOut() => mapErrors(_auth.signOut);

  @override
  Future<void> sendPasswordReset(String email) =>
      mapErrors(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<void> reauthenticate(String password) => mapErrors(() async {
    final user = _current;
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: user.email!, password: password),
    );
  });

  @override
  Future<void> deleteUser() => mapErrors(() => _current.delete());
}
