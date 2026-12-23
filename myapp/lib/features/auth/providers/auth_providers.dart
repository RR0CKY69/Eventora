import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/api_client.dart';
import '../../../core/storage/token_storage.dart';
import '../data/auth_repository.dart';
import '../models/user.dart';

/// Overridden in `main()` with the real instance.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider must be overridden'),
);

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => throw UnimplementedError('tokenStorageProvider must be overridden'),
);

/// Session restored from storage before the app starts.
final initialSessionProvider = Provider<StoredSession>(
  (ref) => StoredSession.empty,
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(baseUrl: ApiClient.defaultBaseUrl),
);

/// Refreshes the cached identity from the backend at startup. Disabled in
/// tests that provide a static session.
final sessionRefreshEnabledProvider = Provider<bool>((ref) => true);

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
  @override
  AuthState build() {
    final session = ref.watch(initialSessionProvider);
    ref.read(apiClientProvider).token = session.token;

    User? user;
    final storedUser = session.user;
    if (storedUser != null) {
      try {
        user = User.fromJson(storedUser);
      } catch (_) {
        user = null;
      }
    }

    if (session.token != null && ref.read(sessionRefreshEnabledProvider)) {
      // Confirm the cached identity (role included) against the backend.
      Future.microtask(_refreshFromServer);
    }

    return AuthState(token: session.token, user: user);
  }

  Future<void> _refreshFromServer() async {
    final token = state.token;
    if (token == null) return;
    try {
      final user = await ref.read(authRepositoryProvider).me();
      state = AuthState(token: token, user: user);
      await ref.read(tokenStorageProvider).save(token: token, user: user.toJson());
    } catch (_) {
      // Keep the cached identity; the API is still the security boundary.
    }
  }

  Future<void> updateProfile({String? name}) async {
    final user = await ref.read(authRepositoryProvider).updateProfile(name: name);
    final token = state.token;
    state = AuthState(token: token, user: user);
    if (token != null) {
      await ref.read(tokenStorageProvider).save(token: token, user: user.toJson());
    }
  }

  Future<void> login({required String email, required String password}) async {
    final result = await ref
        .read(authRepositoryProvider)
        .login(email: email, password: password);
    await _apply(result);
    await _confirmIdentity();
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    String role = 'student',
  }) async {
    final result = await ref
        .read(authRepositoryProvider)
        .register(name: name, email: email, password: password, role: role);
    await _apply(result);
    await _confirmIdentity();
  }

  /// Re-reads the identity from the backend so routing follows the stored role,
  /// not just the local selection.
  Future<void> _confirmIdentity() async {
    if (!ref.read(sessionRefreshEnabledProvider)) return;
    await _refreshFromServer();
  }

  Future<void> logout() async {
    ref.read(apiClientProvider).token = null;
    state = const AuthState();
    await ref.read(tokenStorageProvider).clear();
  }

  Future<void> _apply(AuthResult result) async {
    ref.read(apiClientProvider).token = result.token;
    state = AuthState(token: result.token, user: result.user);
    await ref.read(tokenStorageProvider).save(
          token: result.token,
          user: result.user.toJson(),
        );
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
