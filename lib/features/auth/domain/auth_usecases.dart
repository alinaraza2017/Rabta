import '../../../core/errors/app_exception.dart';
import '../../../core/errors/result.dart';
import '../../../core/utils/validators.dart';
import 'auth_repository.dart';
import 'user_profile.dart';

void _ensureValid(List<String?> errors) {
  final first = errors.nonNulls.firstOrNull;
  if (first != null) throw ValidationException(first);
}

class SignUp {
  const SignUp(this._auth, this._profiles);
  final AuthRepository _auth;
  final ProfileRepository _profiles;

  Future<Result<void>> call({
    required String email,
    required String password,
    required String name,
    required String organisation,
    required String niche,
    required String city,
  }) => Result.guard(() async {
    _ensureValid([
      Validators.name(name),
      Validators.name(organisation, field: 'Organisation'),
      Validators.email(email),
      Validators.password(password),
    ]);
    final user = await _auth.signUp(email.trim(), password);
    await _profiles.save(
      UserProfile(
        uid: user.uid,
        email: user.email,
        name: name.trim(),
        organisation: organisation.trim(),
        niche: niche.trim(),
        city: city.trim(),
      ),
    );
  });
}

class LogIn {
  const LogIn(this._auth);
  final AuthRepository _auth;

  Future<Result<void>> call(String email, String password) =>
      Result.guard(() async {
        _ensureValid([
          Validators.email(email),
          Validators.required(password, field: 'Password'),
        ]);
        await _auth.logIn(email.trim(), password);
      });
}

class SendPasswordReset {
  const SendPasswordReset(this._auth);
  final AuthRepository _auth;

  Future<Result<void>> call(String email) => Result.guard(() {
    _ensureValid([Validators.email(email)]);
    return _auth.sendPasswordReset(email.trim());
  });
}

class SaveProfile {
  const SaveProfile(this._profiles);
  final ProfileRepository _profiles;

  Future<Result<void>> call(UserProfile profile) => Result.guard(() {
    _ensureValid([
      Validators.name(profile.name),
      Validators.name(profile.organisation, field: 'Organisation'),
      Validators.maxLength(profile.niche, 80, field: 'Niche'),
      Validators.maxLength(profile.city, 80, field: 'City'),
    ]);
    return _profiles.save(profile);
  });
}

/// [clearLocalData] wipes on-device caches so the next user sees nothing.
class LogOut {
  const LogOut(this._auth, this._clearLocalData);
  final AuthRepository _auth;
  final Future<void> Function() _clearLocalData;

  Future<Result<void>> call() => Result.guard(() async {
    await _clearLocalData();
    await _auth.logOut();
  });
}

class DeleteAccount {
  const DeleteAccount(this._auth, this._profiles, this._clearLocalData);
  final AuthRepository _auth;
  final ProfileRepository _profiles;
  final Future<void> Function() _clearLocalData;

  /// Re-authenticates first: a wrong password must not cost any data.
  Future<Result<void>> call(String uid, String password) =>
      Result.guard(() async {
        await _auth.reauthenticate(password);
        await _profiles.deleteAllData(uid);
        await _clearLocalData();
        await _auth.deleteUser();
      });
}
