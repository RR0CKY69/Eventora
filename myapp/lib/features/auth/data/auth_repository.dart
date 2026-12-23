import '../../../core/api/api_client.dart';
import '../models/user.dart';

class AuthResult {
  const AuthResult({required this.token, required this.user});

  factory AuthResult.fromJson(Map<String, dynamic> json) => AuthResult(
        token: json['token'] as String,
        user: User.fromJson(json['user'] as Map<String, dynamic>),
      );

  final String token;
  final User user;
}

class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final json = await _api.post(
      '/auth/login',
      body: {'email': email, 'password': password},
    );
    return AuthResult.fromJson(json as Map<String, dynamic>);
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    String role = 'student',
  }) async {
    final json = await _api.post(
      '/auth/register',
      body: {'name': name, 'email': email, 'password': password, 'role': role},
    );
    return AuthResult.fromJson(json as Map<String, dynamic>);
  }

  Future<User> me() async {
    final json = await _api.get('/auth/me');
    return User.fromJson(json as Map<String, dynamic>);
  }

  Future<User> updateProfile({String? name, String? avatarUrl}) async {
    final json = await _api.patch('/auth/me', body: {
      'name': ?name,
      'avatar_url': ?avatarUrl,
    });
    return User.fromJson(json as Map<String, dynamic>);
  }
}
