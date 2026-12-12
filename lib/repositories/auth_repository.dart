import 'package:german_app/models/auth_user.dart';
import 'package:german_app/services/auth_service.dart';

/// Repository coordinating authentication operations through [AuthService].
class AuthRepository {
  final AuthService _authService;

  const AuthRepository(this._authService);

  Future<AuthUser?> getCurrentUser() => _authService.getCurrentUser();

  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) {
    return _authService.signIn(email: email, password: password);
  }

  Future<AuthUser> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    return _authService.signUp(name: name, email: email, password: password);
  }

  Future<void> signOut() => _authService.signOut();
}
