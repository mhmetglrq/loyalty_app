import 'failures.dart';

/// Lightweight Result type — use instead of dartz Either when dartz is not in pubspec.
/// Usage: `Future<Result<User>> login(...) async { ... return Ok(user); }`
sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final AppFailure failure;
}

extension ResultExtension<T> on Result<T> {
  bool get isOk => this is Ok<T>;
  bool get isErr => this is Err<T>;
  T get value => (this as Ok<T>).value;
  AppFailure get failure => (this as Err<T>).failure;

  R fold<R>(R Function(T) onOk, R Function(AppFailure) onErr) => switch (this) {
    Ok<T> ok => onOk(ok.value),
    Err<T> err => onErr(err.failure),
  };
}
