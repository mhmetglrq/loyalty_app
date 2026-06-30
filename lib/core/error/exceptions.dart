import 'failures.dart';

/// Raw exceptions thrown by data layer; mapped to AppFailure in repositories.
sealed class AppException implements Exception {
  const AppException({required this.message});
  final String message;
}

final class NetworkException extends AppException {
  const NetworkException({super.message = 'No internet'});
}

final class ServerException extends AppException {
  const ServerException({required super.message, this.statusCode});
  final int? statusCode;
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException({super.message = 'Unauthorized'});
}

final class NotFoundException extends AppException {
  const NotFoundException({required super.message});
}

final class CacheException extends AppException {
  const CacheException({super.message = 'Cache miss'});
}

/// Maps AppException → AppFailure for use in repository catch blocks.
AppFailure exceptionToFailure(AppException e) => switch (e) {
  NetworkException() => NetworkFailure(message: e.message),
  ServerException() => ServerFailure(
    message: e.message,
    statusCode: e.statusCode,
  ),
  UnauthorizedException() => UnauthorizedFailure(message: e.message),
  NotFoundException() => NotFoundFailure(message: e.message),
  CacheException() => CacheFailure(message: e.message),
};
