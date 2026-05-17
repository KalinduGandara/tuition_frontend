import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'auth_interceptor.dart';
import 'secure_token_storage.dart';

/// Centralized Dio configuration.
///
/// Other layers should depend on [ApiClient] (or the [Dio] it exposes) rather
/// than constructing their own [Dio] instances - this guarantees a single
/// interceptor chain, base URL, and timeout policy across the app.
class ApiClient {
  ApiClient({
    required this.baseUrl,
    required SecureTokenStorage storage,
    Future<void> Function()? onUnauthorized,
  }) : _storage = storage {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 15),
        responseType: ResponseType.json,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      AuthInterceptor(_storage, onUnauthorized: onUnauthorized),
    );

    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          requestHeader: false,
          responseHeader: false,
          error: true,
        ),
      );
    }
  }

  final String baseUrl;
  // ignore: unused_field
  final SecureTokenStorage _storage;
  late final Dio _dio;

  Dio get dio => _dio;
}
