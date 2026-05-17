import 'package:flutter/foundation.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/error/error_mapper.dart';
import '../models/auth_user.dart';
import '../models/user_role.dart';
import '../repositories/auth_repository.dart';

/// High level auth state for the entire app.
///
/// Views/widgets should read [user]/[role] from here via Provider rather than
/// reaching into secure storage directly.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final AuthRepository _repository;

  AuthUser? _user;
  bool _isBootstrapping = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  AuthUser? get user => _user;
  UserRole? get role => _user?.role;
  bool get isAuthenticated => _user != null;
  bool get isBootstrapping => _isBootstrapping;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  /// Convenience: does the current user own this center?
  bool canAccessCenter(String centerId) =>
      _user?.canAccessCenter(centerId) ?? false;

  /// Called once at app start to hydrate session from secure storage.
  Future<void> bootstrap() async {
    try {
      _user = await _repository.restoreSession();
    } on AppException catch (e) {
      _errorMessage = e.message;
    } catch (e, st) {
      _errorMessage = ErrorMapper.map(e, st).message;
    } finally {
      _isBootstrapping = false;
      notifyListeners();
    }
  }

  Future<bool> login({required String email, required String password}) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _repository.login(email: email, password: password);
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e, st) {
      _errorMessage = ErrorMapper.map(e, st).message;
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    _user = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Wired into the [AuthInterceptor]: forces a clean logout when the server
  /// rejects our token.
  Future<void> handleUnauthorized() async {
    if (_user != null) {
      await logout();
    }
  }
}
