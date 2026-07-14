// lib/services/auth_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'package:uuid/uuid.dart';

class AuthService {
  static const _usersKey = 'fl_users';
  static const _currentUserKey = 'fl_current_user';
  static const _uuid = Uuid();

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  // ─── Register ────────────────────────────────────────────────────────────
  Future<String?> register(
      String username, String email, String password) async {
    final prefs = await _prefs;
    final List<dynamic> users = _getUsers(prefs);

    if (users.any((u) => (u as Map)['email'] == email)) {
      return 'Email already registered';
    }

    final user = UserModel(
      id: _uuid.v4(),
      username: username,
      email: email,
      password: password,
      createdAt: DateTime.now(),
    );
    users.add(user.toMap());
    await prefs.setString(_usersKey, jsonEncode(users));
    await prefs.setString(_currentUserKey, jsonEncode(user.toMap()));
    return null; // success
  }

  // ─── Login ────────────────────────────────────────────────────────────────
  Future<String?> login(String email, String password) async {
    final prefs = await _prefs;
    final List<dynamic> users = _getUsers(prefs);

    dynamic found;
    for (final u in users) {
      if ((u as Map)['email'] == email && u['password'] == password) {
        found = u;
        break;
      }
    }

    if (found == null) return 'Invalid email or password';
    await prefs.setString(_currentUserKey, jsonEncode(found));
    return null;
  }

  // ─── Get current user ────────────────────────────────────────────────────
  Future<UserModel?> getCurrentUser() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_currentUserKey);
    if (raw == null) return null;
    try {
      return UserModel.fromMap(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  // ─── Logout ───────────────────────────────────────────────────────────────
  Future<void> logout() async {
    final prefs = await _prefs;
    await prefs.remove(_currentUserKey);
  }

  // ─── Update username ──────────────────────────────────────────────────────
  Future<String?> updateUsername(String userId, String newUsername) async {
    if (newUsername.trim().isEmpty) return 'Name cannot be empty';
    final prefs = await _prefs;
    final users = _getUsers(prefs);
    final idx = _findIndex(users, userId);
    if (idx == -1) return 'User not found';
    (users[idx] as Map)['username'] = newUsername.trim();
    await _saveUsers(prefs, users);
    await prefs.setString(_currentUserKey, jsonEncode(users[idx]));
    return null;
  }

  // ─── Update password ──────────────────────────────────────────────────────
  Future<String?> updatePassword(
      String userId, String oldPassword, String newPassword) async {
    if (newPassword.length < 6) return 'Password must be at least 6 characters';
    final prefs = await _prefs;
    final users = _getUsers(prefs);
    final idx = _findIndex(users, userId);
    if (idx == -1) return 'User not found';
    if ((users[idx] as Map)['password'] != oldPassword) {
      return 'Current password is incorrect';
    }
    (users[idx] as Map)['password'] = newPassword;
    await _saveUsers(prefs, users);
    await prefs.setString(_currentUserKey, jsonEncode(users[idx]));
    return null;
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────
  List<dynamic> _getUsers(SharedPreferences prefs) {
    final raw = prefs.getString(_usersKey);
    if (raw == null) return [];
    try {
      return jsonDecode(raw) as List<dynamic>;
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveUsers(
      SharedPreferences prefs, List<dynamic> users) async {
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  int _findIndex(List<dynamic> users, String userId) {
    for (int i = 0; i < users.length; i++) {
      if ((users[i] as Map)['id'] == userId) return i;
    }
    return -1;
  }
}
