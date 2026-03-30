import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const _storageKey = 'techfit_users';

  Map<String, String> _users = {};

  AuthService() {
    _loadUsers();
  }

  /// Load users from shared preferences into the in-memory map.
  Future<void> _loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);
    if (jsonString != null) {
      try {
        final Map decoded = json.decode(jsonString);
        _users = decoded.cast<String, String>();
      } catch (_) {
        _users = {};
      }
    }
  }

  /// Persist current user map to storage.
  Future<void> _saveUsers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, json.encode(_users));
  }

  /// Registers a user and persists the change. Returns false if email exists.
  Future<bool> register(String email, String password) async {
    await _loadUsers();
    if (_users.containsKey(email)) return false;
    _users[email] = password;
    await _saveUsers();
    return true;
  }

  /// Checks credentials against persistent storage.
  Future<bool> login(String email, String password) async {
    await _loadUsers();
    return _users[email] == password;
  }
}
