import '../services/logger.dart';
import 'app_exception.dart';
import 'exception_mapper.dart';

/// Outcome of a use case. Callers must handle both branches.
sealed class Result<T> {
  const Result();

  /// Runs [body], converting anything thrown into a [Failure].
  static Future<Result<T>> guard<T>(Future<T> Function() body) async {
    try {
      return Success(await body());
    } catch (e, s) {
      final mapped = mapException(e);
      appLogger.w(mapped.toString(), error: e, stackTrace: s);
      return Failure(mapped);
    }
  }

  bool get isSuccess => this is Success<T>;

  T? get valueOrNull => switch (this) {
    Success(:final value) => value,
    Failure() => null,
  };

  AppException? get errorOrNull => switch (this) {
    Success() => null,
    Failure(:final error) => error,
  };

  R when<R>({
    required R Function(T value) success,
    required R Function(AppException error) failure,
  }) => switch (this) {
    Success(:final value) => success(value),
    Failure(:final error) => failure(error),
  };

  /// Unwraps the value or throws the [AppException] (used by providers, whose
  /// `AsyncValue.error` state is rendered by `ErrorView`).
  T getOrThrow() => switch (this) {
    Success(:final value) => value,
    Failure(:final error) => throw error,
  };
}

final class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;
}

final class Failure<T> extends Result<T> {
  const Failure(this.error);
  final AppException error;
}
