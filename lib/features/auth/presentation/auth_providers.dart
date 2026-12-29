import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/services/firebase_providers.dart';
import '../../../core/services/local_store.dart';
import '../data/firebase_auth_repository.dart';
import '../data/firestore_profile_repository.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_usecases.dart';
import '../domain/user_profile.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(ref.watch(firebaseAuthProvider)),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => FirestoreProfileRepository(ref.watch(firestoreProvider)),
);

/// Observer pattern: the router and every user-scoped provider react to this.
final authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).watchUser(),
);

/// The signed-in user's id. Everything user-scoped depends on it, so logging
/// out disposes all of that user's streams.
final uidProvider = Provider<String>((ref) {
  final uid = ref.watch(authStateProvider.select((s) => s.value?.uid));
  if (uid == null) throw const AuthException('Please log in to continue.');
  return uid;
});

final profileProvider = StreamProvider<UserProfile>((ref) {
  final uid = ref.watch(uidProvider);
  final email = ref.watch(authStateProvider).value?.email ?? '';
  return ref
      .watch(profileRepositoryProvider)
      .watch(uid)
      .map((p) => p ?? UserProfile(uid: uid, email: email));
});

final signUpProvider = Provider(
  (ref) => SignUp(
    ref.watch(authRepositoryProvider),
    ref.watch(profileRepositoryProvider),
  ),
);
final logInProvider = Provider(
  (ref) => LogIn(ref.watch(authRepositoryProvider)),
);
final sendPasswordResetProvider = Provider(
  (ref) => SendPasswordReset(ref.watch(authRepositoryProvider)),
);
final saveProfileProvider = Provider(
  (ref) => SaveProfile(ref.watch(profileRepositoryProvider)),
);
final logOutProvider = Provider(
  (ref) => LogOut(
    ref.watch(authRepositoryProvider),
    ref.watch(aiCacheStoreProvider).clear,
  ),
);
final deleteAccountProvider = Provider(
  (ref) => DeleteAccount(
    ref.watch(authRepositoryProvider),
    ref.watch(profileRepositoryProvider),
    ref.watch(aiCacheStoreProvider).clear,
  ),
);
