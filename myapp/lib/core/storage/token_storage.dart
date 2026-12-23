import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StoredSession {
  const StoredSession({this.token, this.user});

  static const empty = StoredSession();

  final String? token;
  final Map<String, dynamic>? user;

  bool get isEmpty => token == null;
}

/// Persists the JWT and the cached user.
///
/// On Android/iOS the values live in the platform keystore through
/// `flutter_secure_storage`. Web (and desktop) use `SharedPreferences`, since
/// a browser has no secure keystore and the web build is a demo target.
class TokenStorage {
  TokenStorage(
    this._prefs, {
    required this.useSecureStorage,
    FlutterSecureStorage? secureStorage,
  }) : _secure = secureStorage ?? const FlutterSecureStorage();

  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';

  final SharedPreferences _prefs;
  final FlutterSecureStorage _secure;
  final bool useSecureStorage;

  Future<StoredSession> read() async {
    final token = useSecureStorage
        ? await _secure.read(key: _tokenKey)
        : _prefs.getString(_tokenKey);
    final rawUser = useSecureStorage
        ? await _secure.read(key: _userKey)
        : _prefs.getString(_userKey);

    Map<String, dynamic>? user;
    if (rawUser != null) {
      try {
        user = jsonDecode(rawUser) as Map<String, dynamic>;
      } on FormatException {
        user = null;
      }
    }
    if (token == null || (rawUser != null && user == null)) {
      return StoredSession.empty;
    }
    return StoredSession(token: token, user: user);
  }

  Future<void> save({
    required String token,
    required Map<String, dynamic> user,
  }) async {
    if (useSecureStorage) {
      await _secure.write(key: _tokenKey, value: token);
      await _secure.write(key: _userKey, value: jsonEncode(user));
    } else {
      await _prefs.setString(_tokenKey, token);
      await _prefs.setString(_userKey, jsonEncode(user));
    }
  }

  Future<void> clear() async {
    if (useSecureStorage) {
      await _secure.delete(key: _tokenKey);
      await _secure.delete(key: _userKey);
    } else {
      await _prefs.remove(_tokenKey);
      await _prefs.remove(_userKey);
    }
  }
}
