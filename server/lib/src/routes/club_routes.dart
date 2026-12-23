import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../api.dart';
import '../db.dart';
import '../middleware/auth.dart';

class ClubRoutes {
  ClubRoutes({required this.db, required this.jwtSecret});

  final Db db;
  final String jwtSecret;

  Router get router {
    Handler protected(Handler handler) =>
        Pipeline().addMiddleware(requireAuth(jwtSecret)).addHandler(handler);

    return Router()
      ..get('/', _list)
      ..get('/<id>', _getOne)
      ..post('/<id>/follow', protected(_follow))
      ..delete('/<id>/follow', protected(_unfollow));
  }

  Future<Response> _list(Request request) async {
    final rows = await db.query('''
      SELECT c.id, c.name, c.description, c.logo_url,
             (SELECT count(*)::int FROM events e
               WHERE e.club_id = c.id) AS event_count,
             (SELECT count(*)::int FROM club_follows cf
               WHERE cf.club_id = c.id) AS follower_count
      FROM clubs c
      ORDER BY c.name
    ''');
    return jsonResponse(rowsToJson(rows.map((row) => row.toColumnMap())));
  }

  Future<Response> _getOne(Request request) async {
    final id = requireUuid(request.params['id']);
    final rows = await db.query(
      '''
      SELECT c.id, c.name, c.description, c.logo_url,
             (SELECT count(*)::int FROM events e
               WHERE e.club_id = c.id) AS event_count,
             (SELECT count(*)::int FROM club_follows cf
               WHERE cf.club_id = c.id) AS follower_count
      FROM clubs c
      WHERE c.id = @id
      ''',
      parameters: {'id': id},
    );
    if (rows.isEmpty) throw ApiException(404, 'Club not found');
    return jsonResponse(rowToJson(rows.first.toColumnMap()));
  }

  Future<Response> _follow(Request request) async {
    final user = request.authUser;
    final clubId = requireUuid(request.params['id']);

    final exists = await db.query(
      'SELECT id FROM clubs WHERE id = @id',
      parameters: {'id': clubId},
    );
    if (exists.isEmpty) throw ApiException(404, 'Club not found');

    await db.query(
      '''
      INSERT INTO club_follows (user_id, club_id)
      VALUES (@userId, @clubId)
      ON CONFLICT DO NOTHING
      ''',
      parameters: {'userId': user.id, 'clubId': clubId},
    );
    return jsonResponse({'following': true});
  }

  Future<Response> _unfollow(Request request) async {
    final user = request.authUser;
    final clubId = requireUuid(request.params['id']);
    await db.query(
      'DELETE FROM club_follows WHERE user_id = @userId AND club_id = @clubId',
      parameters: {'userId': user.id, 'clubId': clubId},
    );
    return jsonResponse({'following': false});
  }
}
