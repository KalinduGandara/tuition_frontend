import 'package:dio/dio.dart';

import 'secure_token_storage.dart';

/// Attaches the bearer token to every outgoing request and signals the
/// auth layer when the server rejects the token (401).
///
/// We deliberately keep token refresh OUT of this interceptor - refresh
/// flows are orchestrated by [AuthProvider] so logout/redirect logic
/// stays in a single place.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._storage, {this.onUnauthorized});

  final SecureTokenStorage _storage;

  /// Called on every 401 response. Typically wired to `AuthProvider.logout`.
  final Future<void> Function()? onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Don't attach a token if the endpoint explicitly opts out (e.g. login).
    final bool skip = options.extra['skipAuth'] == true;
    if (!skip) {
      final token = await _storage.readAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 && onUnauthorized != null) {
      // Fire and forget - the caller (provider) handles UI redirect.
      await onUnauthorized!.call();
    }
    handler.next(err);
  }
}
