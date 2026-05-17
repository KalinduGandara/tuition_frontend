import 'dart:io';

import 'package:dio/dio.dart';

import 'app_exception.dart';

/// Maps low-level transport errors to typed [AppException]s for the UI.
class ErrorMapper {
  ErrorMapper._();

  /// Convert any thrown object into a concrete [AppException].
  static AppException map(Object error, [StackTrace? stack]) {
    if (error is AppException) return error;

    if (error is DioException) {
      return _mapDio(error, stack);
    }

    if (error is SocketException) {
      return NetworkException(
        'No internet connection. Check your network and try again.',
        cause: error,
        stackTrace: stack,
      );
    }

    return UnknownException(
      'Something went wrong. Please try again.',
      error,
      stack,
    );
  }

  static AppException _mapDio(DioException error, StackTrace? stack) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException(
          'The request timed out. Please try again.',
          cause: error,
          stackTrace: stack,
        );

      case DioExceptionType.connectionError:
        return NetworkException(
          'Unable to reach the server. Check your connection.',
          cause: error,
          stackTrace: stack,
        );

      case DioExceptionType.badCertificate:
        return NetworkException(
          'Secure connection failed.',
          cause: error,
          stackTrace: stack,
        );

      case DioExceptionType.cancel:
        return const UnknownException('The request was cancelled.');

      case DioExceptionType.badResponse:
        return _mapStatus(error, stack);

      case DioExceptionType.unknown:
        return UnknownException(error.message ?? 'Unexpected error.', error, stack);
    }
  }

  static AppException _mapStatus(DioException error, StackTrace? stack) {
    final int? status = error.response?.statusCode;
    final String? serverMsg = _extractMessage(error.response?.data);

    switch (status) {
      case 400:
      case 422:
        return BadRequestException(
          serverMsg ?? 'The request was invalid.',
          cause: error,
          stackTrace: stack,
        );
      case 401:
        return UnauthorizedException(
          serverMsg ?? 'Your session has expired. Please sign in again.',
          error,
          stack,
        );
      case 403:
        return ForbiddenException(
          serverMsg ?? 'You do not have permission to perform this action.',
          error,
          stack,
        );
      case 404:
        return NotFoundException(
          serverMsg ?? 'The requested resource was not found.',
          error,
          stack,
        );
      case 500:
      case 502:
      case 503:
      case 504:
        return ServerException(
          serverMsg ?? 'The server is unavailable right now.',
          error,
          stack,
        );
      default:
        return UnknownException(
          serverMsg ?? 'Unexpected error (HTTP $status).',
          error,
          stack,
        );
    }
  }

  /// Try to pull a friendly error message out of a JSON error body.
  static String? _extractMessage(Object? body) {
    if (body is Map) {
      for (final key in const ['message', 'error', 'detail', 'msg']) {
        final value = body[key];
        if (value is String && value.isNotEmpty) return value;
      }
    }
    if (body is String && body.isNotEmpty) return body;
    return null;
  }
}
