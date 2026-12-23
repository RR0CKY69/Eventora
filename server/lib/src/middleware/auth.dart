import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:shelf/shelf.dart';

import '../api.dart';

class AuthUser {
  const AuthUser({required this.id, required this.role});

  final String id;
  final String role;
}

const _userContextKey = 'authUser';

extension AuthRequest on Request {
  AuthUser get authUser {
    final user = context[_userContextKey];
    if (user is! AuthUser) {
      throw ApiException(401, 'Authentication required');
    }
    return user;
  }
}

String createToken(AuthUser user, String secret) {
  final jwt = JWT(
    {'sub': user.id, 'role': user.role},
    issuer: 'campus-connect',
  );
  return jwt.sign(SecretKey(secret), expiresIn: const Duration(hours: 12));
}

/// Requires a valid bearer token. Optionally restricts access to [roles].
Middleware requireAuth(String secret, {List<String> roles = const []}) {
  return (inner) {
    return (request) async {
      final header = request.headers['authorization'];
      if (header == null || !header.toLowerCase().startsWith('bearer ')) {
        throw ApiException(401, 'Missing bearer token');
      }

      final token = header.substring(7).trim();
      final AuthUser user;
      try {
        final jwt = JWT.verify(token, SecretKey(secret));
        final payload = jwt.payload as Map<String, dynamic>;
        user = AuthUser(
          id: payload['sub'] as String,
          role: payload['role'] as String,
        );
      } catch (_) {
        throw ApiException(401, 'Invalid or expired token');
      }

      if (roles.isNotEmpty && !roles.contains(user.role)) {
        throw ApiException(403, 'This action requires role: ${roles.join(' or ')}');
      }

      return inner(
        request.change(context: {...request.context, _userContextKey: user}),
      );
    };
  };
}
