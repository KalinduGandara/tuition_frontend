import 'package:dio/dio.dart';

import '../../../core/error/error_mapper.dart';
import '../../../core/network/secure_token_storage.dart';
import '../models/auth_user.dart';

/// Talks to the auth API. Knows nothing about UI / Provider state.
class AuthRepository {
  AuthRepository({required Dio dio, required SecureTokenStorage storage})
      : _dio = dio,
        _storage = storage;

  final Dio _dio;
  final SecureTokenStorage _storage;

  /// Exchanges credentials for a JWT and persists it securely.
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'email': email, 'password': password},
        options: Options(extra: const {'skipAuth': true}),
      );

      final data = response.data ?? const {};
      final String accessToken = data['accessToken'] as String;
      final String? refreshToken = data['refreshToken'] as String?;
      final user = AuthUser.fromJson(
        (data['user'] as Map).cast<String, dynamic>(),
      );

      await _storage.writeAccessToken(accessToken);
      if (refreshToken != null) {
        await _storage.writeRefreshToken(refreshToken);
      }
      await _storage.writeUserJson(user.encode());

      return user;
    } catch (e, st) {
      throw ErrorMapper.map(e, st);
    }
  }

  /// Restores a previously-authenticated session from secure storage.
  Future<AuthUser?> restoreSession() async {
    try {
      final token = await _storage.readAccessToken();
      final raw = await _storage.readUserJson();
      if (token == null || raw == null) return null;
      return AuthUser.decode(raw);
    } catch (e, st) {
      throw ErrorMapper.map(e, st);
    }
  }

  Future<void> logout() async {
    await _storage.clear();
  }
}
