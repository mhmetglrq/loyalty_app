/// Sealed failure hierarchy — returned from Repository methods.
/// Use in domain layer; never expose raw exceptions to presentation.
sealed class AppFailure {
  const AppFailure({required this.message});
  final String message;
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure({super.message = 'No internet connection'});
}

final class ServerFailure extends AppFailure {
  const ServerFailure({required super.message, this.statusCode});
  final int? statusCode;
}

final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure({
    super.message = 'Session expired. Please log in again.',
  });
}

final class NotFoundFailure extends AppFailure {
  const NotFoundFailure({required super.message});
}

final class CacheFailure extends AppFailure {
  const CacheFailure({super.message = 'Local data not available'});
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure({required super.message, this.field});
  final String? field;
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure({super.message = 'An unexpected error occurred'});
}

typedef Failure = AppFailure;

extension FailureX on AppFailure {
  String get userMessage => message;
}
