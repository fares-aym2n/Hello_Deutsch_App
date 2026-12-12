import 'dart:convert';

import 'package:german_app/models/auth_user.dart';
import 'package:german_app/services/local_storage_service.dart';

/// Exception thrown when an authentication operation fails.
class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Integration-ready authentication contract.
///
/// Replace [LocalAuthService] with a remote/Firebase implementation when a
/// backend authentication service is connected.
abstract class AuthService {
  Future<AuthUser?> getCurrentUser();

  Future<AuthUser> signIn({
    required String email,
    required String password,
  });

  Future<AuthUser> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signOut();
}

/// Local [AuthService] backed by [LocalStorageService] so sign-up, sign-in,
/// and session persistence work out of the box without a remote backend.
class LocalAuthService implements AuthService {
  static const String _usersStorageKey = 'auth_registered_users_v1';
  static const String _sessionStorageKey = 'auth_current_user_v1';

  final LocalStorageService _storage;

  LocalAuthService(this._storage);

  @override
  Future<AuthUser?> getCurrentUser() async {
    final rawSession = await _storage.getString(_sessionStorageKey);
    if (rawSession == null || rawSession.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(rawSession) as Map<String, dynamic>;
      final user = AuthUser.fromJson(decoded);
      return user.id.isEmpty ? null : user;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await _loadRegisteredUsers();
    final matched = users.cast<Map<String, dynamic>?>().firstWhere(
          (entry) =>
              (entry?['email'] as String? ?? '').toLowerCase() ==
              normalizedEmail,
          orElse: () => null,
        );

    if (matched == null) {
      throw const AuthException('No account found for this email.');
    }

    final expectedHash = matched['passwordHash'] as String? ?? '';
    if (expectedHash != _hashPassword(password, normalizedEmail)) {
      throw const AuthException('Incorrect email or password.');
    }

    final user = AuthUser.fromJson(matched);
    await _saveSession(user);
    return user;
  }

  @override
  Future<AuthUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();
    final users = await _loadRegisteredUsers();

    final exists = users.any(
      (entry) =>
          (entry['email'] as String? ?? '').toLowerCase() == normalizedEmail,
    );
    if (exists) {
      throw const AuthException('An account with this email already exists.');
    }

    final user = AuthUser(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmedName,
      email: normalizedEmail,
    );

    users.add({
      ...user.toJson(),
      'passwordHash': _hashPassword(password, normalizedEmail),
    });

    await _storage.setString(_usersStorageKey, jsonEncode(users));
    await _saveSession(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    await _storage.remove(_sessionStorageKey);
  }

  Future<void> _saveSession(AuthUser user) async {
    await _storage.setString(_sessionStorageKey, jsonEncode(user.toJson()));
  }

  Future<List<Map<String, dynamic>>> _loadRegisteredUsers() async {
    final raw = await _storage.getString(_usersStorageKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return [];
    }
  }

  // Deterministic salted FNV-1a digest so raw passwords are not persisted.
  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt::$password');
    var hash = 0x811c9dc5;
    for (final byte in bytes) {
      hash ^= byte;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}
