import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../api.dart';
import '../db.dart';

class ClubRoutes {
  ClubRoutes({required this.db});

  final Db db;

  Router get router => Router()
    ..get('/', _list)
    ..get('/<id>', _getOne);

  Future<Response> _list(Request request) async {
    final rows = await db.query('''
      SELECT c.id, c.name, c.description, c.logo_url,
             (SELECT count(*)::int FROM events e WHERE e.club_id = c.id) AS event_count
      FROM clubs c
      ORDER BY c.name
    ''');
    return jsonResponse(rowsToJson(rows.map((row) => row.toColumnMap())));
  }

  Future<Response> _getOne(Request request) async {
    final id = requireUuid(request.params['id']);
    final rows = await db.query(
      'SELECT id, name, description, logo_url FROM clubs WHERE id = @id',
      parameters: {'id': id},
    );
    if (rows.isEmpty) throw ApiException(404, 'Club not found');
    return jsonResponse(rowToJson(rows.first.toColumnMap()));
  }
}
