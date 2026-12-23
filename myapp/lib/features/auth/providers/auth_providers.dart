import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/api_client.dart';
import '../data/auth_repository.dart';
import '../models/user.dart';

/// Overridden in `main()` with the real instance.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider must be overridden'),
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(baseUrl: ApiClient.defaultBaseUrl),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);

class AuthState {
  const AuthState({this.token, this.user});

  final String? token;
  final User? user;

  bool get isAuthenticated => token != null;
}

class AuthController extends Notifier<AuthState> {
  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';

  @override
  AuthState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final token = prefs.getString(_tokenKey);

    User? user;
    final rawUser = prefs.getString(_userKey);
    if (rawUser != null) {
      try {
        user = User.fromJson(jsonDecode(rawUser) as Map<String, dynamic>);
      } on FormatException {
        user = null;
      }
    }

    ref.read(apiClientProvider).token = token;
    return AuthState(token: token, user: user);
  }

  Future<void> login({required String email, required String password}) async {
    final result = await ref
        .read(authRepositoryProvider)
        .login(email: email, password: password);
    await _apply(result);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final result = await ref
        .read(authRepositoryProvider)
        .register(name: name, email: email, password: password);
    await _apply(result);
  }

  Future<void> logout() async {
    ref.read(apiClientProvider).token = null;
    state = const AuthState();
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  Future<void> _apply(AuthResult result) async {
    ref.read(apiClientProvider).token = result.token;
    state = AuthState(token: result.token, user: result.user);

    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_tokenKey, result.token);
    await prefs.setString(_userKey, jsonEncode(result.user.toJson()));
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
