/// Root of every error the app understands. The data layer maps SDK errors to
/// one of these, so no Firebase or Gemini exception ever reaches the UI.
///
/// [message] is always safe to show to the user; [cause] is only for logs.
sealed class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() =>
      '$runtimeType: $message${cause == null ? '' : ' (cause: $cause)'}';
}

final class NetworkException extends AppException {
  const NetworkException({
    String message = 'No internet connection. Check your network and retry.',
    super.cause,
  }) : super(message);
}

final class AuthException extends AppException {
  const AuthException(super.message, {super.cause});

  /// Turns a Firebase Auth error code into a friendly message.
  factory AuthException.fromCode(String code, {Object? cause}) {
    final message = switch (code) {
      'wrong-password' ||
      'invalid-credential' ||
      'user-not-found' => 'Email or password is incorrect.',
      'email-already-in-use' =>
        'An account already exists for this email. Try logging in.',
      'weak-password' => 'Choose a stronger password (at least 8 characters).',
      'invalid-email' => 'That email address is not valid.',
      'user-disabled' => 'This account has been disabled.',
      'too-many-requests' => 'Too many attempts. Please wait and try again.',
      'requires-recent-login' => 'Please log in again to continue.',
      'operation-not-allowed' =>
        'Email sign-in is not enabled for this Firebase project.',
      _ => 'Could not sign you in. Please try again.',
    };
    return AuthException(message, cause: cause);
  }
}

final class PermissionDeniedException extends AppException {
  const PermissionDeniedException({
    String message = 'You do not have access to this data.',
    super.cause,
  }) : super(message);
}

final class NotFoundException extends AppException {
  const NotFoundException({
    String message = 'This item no longer exists.',
    super.cause,
  }) : super(message);
}

final class ValidationException extends AppException {
  const ValidationException(super.message, {super.cause});
}

final class InvalidStageTransitionException extends AppException {
  const InvalidStageTransitionException(String from, String to)
    : super('A partner cannot move from "$from" to "$to".');
}

final class PlanLimitException extends AppException {
  const PlanLimitException(super.message);
}

final class AiQuotaException extends AppException {
  const AiQuotaException({
    String message = 'The AI service is busy right now. Try again shortly.',
    super.cause,
  }) : super(message);
}

final class AiInvalidResponseException extends AppException {
  const AiInvalidResponseException({
    String message = 'The AI gave an unusable answer. Please regenerate.',
    super.cause,
  }) : super(message);
}

final class AiTimeoutException extends AppException {
  const AiTimeoutException({
    String message = 'The AI took too long to answer. Please retry.',
    super.cause,
  }) : super(message);
}

final class StorageException extends AppException {
  const StorageException({
    String message = 'The file could not be saved or opened.',
    super.cause,
  }) : super(message);
}

final class UnknownException extends AppException {
  const UnknownException({
    String message = 'Something went wrong. Please try again.',
    super.cause,
  }) : super(message);
}
