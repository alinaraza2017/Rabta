import 'user_profile.dart';

/// Repository pattern: identity operations, hiding Firebase Auth.
abstract interface class AuthRepository {
  Stream<AppUser?> watchUser();
  Future<AppUser> signUp(String email, String password);
  Future<AppUser> logIn(String email, String password);
  Future<void> logOut();
  Future<void> sendPasswordReset(String email);
  Future<void> reauthenticate(String password);
  Future<void> deleteUser();
}

/// Repository pattern: the user's profile document and data root.
abstract interface class ProfileRepository {
  Stream<UserProfile?> watch(String uid);
  Future<UserProfile?> get(String uid);
  Future<void> save(UserProfile profile);

  /// Removes every document stored below `users/{uid}`.
  Future<void> deleteAllData(String uid);
}
