import 'package:bcrypt/bcrypt.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../api.dart';
import '../db.dart';
import '../middleware/auth.dart';

class AuthRoutes {
  AuthRoutes({required this.db, required this.jwtSecret});

  final Db db;
  final String jwtSecret;

  static const _userColumns =
      'id, name, email, role, club_id, avatar_url, created_at';

  Router get router {
    Handler protected(Handler handler) =>
        Pipeline().addMiddleware(requireAuth(jwtSecret)).addHandler(handler);

    return Router()
      ..post('/register', _register)
      ..post('/login', _login)
      ..get('/me', protected(_me))
      ..get('/me/rsvps', protected(_myRsvps));
  }

  Future<Response> _register(Request request) async {
    final body = await readJsonBody(request);
    final name = (body['name'] as String?)?.trim() ?? '';
    final email = (body['email'] as String?)?.trim().toLowerCase() ?? '';
    final password = body['password'] as String? ?? '';

    if (name.isEmpty) throw ApiException(400, 'Name is required');
    if (!email.contains('@')) throw ApiException(400, 'A valid email is required');
    if (password.length < 8) {
      throw ApiException(400, 'Password must be at least 8 characters');
    }

    final existing = await db.query(
      'SELECT id FROM users WHERE email = @email',
      parameters: {'email': email},
    );
    if (existing.isNotEmpty) {
      throw ApiException(409, 'An account with this email already exists');
    }

    final hash = BCrypt.hashpw(password, BCrypt.gensalt());
    final rows = await db.query(
      '''
      INSERT INTO users (name, email, password_hash)
      VALUES (@name, @email, @hash)
      RETURNING $_userColumns
      ''',
      parameters: {'name': name, 'email': email, 'hash': hash},
    );

    final user = rowToJson(rows.first.toColumnMap());
    final token = createToken(
      AuthUser(id: user['id'] as String, role: user['role'] as String),
      jwtSecret,
    );
    return jsonResponse({'token': token, 'user': user}, status: 201);
  }

  Future<Response> _login(Request request) async {
    final body = await readJsonBody(request);
    final email = (body['email'] as String?)?.trim().toLowerCase() ?? '';
    final password = body['password'] as String? ?? '';

    final rows = await db.query(
      'SELECT $_userColumns, password_hash FROM users WHERE email = @email',
      parameters: {'email': email},
    );
    if (rows.isEmpty) {
      throw ApiException(401, 'Invalid email or password');
    }

    final user = rows.first.toColumnMap();
    if (!BCrypt.checkpw(password, user['password_hash'] as String)) {
      throw ApiException(401, 'Invalid email or password');
    }
    user.remove('password_hash');

    final json = rowToJson(user);
    final token = createToken(
      AuthUser(id: json['id'] as String, role: json['role'] as String),
      jwtSecret,
    );
    return jsonResponse({'token': token, 'user': json});
  }

  Future<Response> _me(Request request) async {
    final user = request.authUser;
    final rows = await db.query(
      'SELECT $_userColumns FROM users WHERE id = @id',
      parameters: {'id': user.id},
    );
    if (rows.isEmpty) throw ApiException(404, 'User not found');
    return jsonResponse(rowToJson(rows.first.toColumnMap()));
  }

  Future<Response> _myRsvps(Request request) async {
    final user = request.authUser;
    final rows = await db.query(
      '''
      SELECT r.id, r.status, r.qr_token, r.checked_in_at, r.created_at,
             e.id AS event_id, e.title, e.starts_at, e.ends_at, e.location,
             c.name AS club_name
      FROM rsvps r
      JOIN events e ON e.id = r.event_id
      JOIN clubs c ON c.id = e.club_id
      WHERE r.user_id = @userId AND r.status <> 'cancelled'
      ORDER BY e.starts_at
      ''',
      parameters: {'userId': user.id},
    );
    return jsonResponse(rowsToJson(rows.map((row) => row.toColumnMap())));
  }
}
