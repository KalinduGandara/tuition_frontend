/// Base class for every error surfaced to the UI layer.
///
/// Repositories and providers should ONLY throw subclasses of [AppException]
/// so views can pattern-match against well known failure modes instead of
/// inspecting raw [DioException] / [SocketException] objects.
sealed class AppException implements Exception {
  const AppException(this.message, {this.cause, this.stackTrace});

  /// Human readable error message safe to display in the UI.
  final String message;

  /// Underlying error object (e.g. [DioException]) for diagnostics/logging.
  final Object? cause;

  final StackTrace? stackTrace;

  @override
  String toString() => '$runtimeType: $message';
}

/// No internet / DNS / timeout.
class NetworkException extends AppException {
  const NetworkException(super.message, {super.cause, super.stackTrace});
}

/// Server returned 4xx (excluding 401/403/404 which have dedicated classes).
class BadRequestException extends AppException {
  const BadRequestException(super.message, {super.cause, super.stackTrace});
}

/// 401 - invalid or expired JWT.
class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'Your session has expired. Please sign in again.',
    Object? cause,
    StackTrace? stackTrace,
  ]) : super(cause: cause, stackTrace: stackTrace);
}

/// 403 - authenticated but role / center scope does not permit the action.
class ForbiddenException extends AppException {
  const ForbiddenException([
    super.message = 'You do not have permission to perform this action.',
    Object? cause,
    StackTrace? stackTrace,
  ]) : super(cause: cause, stackTrace: stackTrace);
}

/// 404 - resource not found.
class NotFoundException extends AppException {
  const NotFoundException([
    super.message = 'The requested resource was not found.',
    Object? cause,
    StackTrace? stackTrace,
  ]) : super(cause: cause, stackTrace: stackTrace);
}

/// 5xx - server side failure.
class ServerException extends AppException {
  const ServerException([
    super.message = 'The server encountered an error. Please try again later.',
    Object? cause,
    StackTrace? stackTrace,
  ]) : super(cause: cause, stackTrace: stackTrace);
}

/// Local cache / serialization / unknown failure.
class CacheException extends AppException {
  const CacheException(super.message, {super.cause, super.stackTrace});
}

/// Catch-all for anything we have not classified.
class UnknownException extends AppException {
  const UnknownException([
    super.message = 'Something went wrong. Please try again.',
    Object? cause,
    StackTrace? stackTrace,
  ]) : super(cause: cause, stackTrace: stackTrace);
}
