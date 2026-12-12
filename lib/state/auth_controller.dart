import 'package:flutter/foundation.dart';
import 'package:german_app/models/auth_user.dart';
import 'package:german_app/repositories/auth_repository.dart';
import 'package:german_app/services/auth_service.dart';

/// Manages authentication state and user session lifecycle.
class AuthController extends ChangeNotifier {
  final AuthRepository _repository;

  AuthUser? _currentUser;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;
  bool _disposed = false;

  AuthController(this._repository);

  AuthUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;

  Future<void> initialize() async {
    if (_isInitialized) return;
    _currentUser = await _repository.getCurrentUser();
    _isInitialized = true;
    _safeNotify();
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _currentUser = await _repository.signIn(
        email: email,
        password: password,
      );
      _isInitialized = true;
      _setLoading(false);
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = 'Unable to sign in. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _currentUser = await _repository.signUp(
        name: name,
        email: email,
        password: password,
      );
      _isInitialized = true;
      _setLoading(false);
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = 'Unable to create account. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    await _repository.signOut();
    _currentUser = null;
    _errorMessage = null;
    _setLoading(false);
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    _safeNotify();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    _safeNotify();
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
