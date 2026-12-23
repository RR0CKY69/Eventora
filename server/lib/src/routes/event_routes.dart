import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../api.dart';
import '../db.dart';
import '../middleware/auth.dart';

class EventRoutes {
  EventRoutes({required this.db, required this.jwtSecret});

  final Db db;
  final String jwtSecret;

  static const _categories = [
    'academic',
    'sports',
    'music',
    'tech',
    'social',
    'career',
    'other',
  ];

  static const _eventSelect = '''
    SELECT e.id, e.title, e.description, e.category, e.location,
           e.starts_at, e.ends_at, e.capacity, e.cover_url, e.status,
           e.club_id, c.name AS club_name,
           (SELECT count(*)::int FROM rsvps r
             WHERE r.event_id = e.id AND r.status = 'going') AS going_count
    FROM events e
    JOIN clubs c ON c.id = e.club_id
  ''';

  Router get router {
    Handler organizer(Handler handler) => Pipeline()
        .addMiddleware(requireAuth(jwtSecret, roles: ['organizer', 'admin']))
        .addHandler(handler);

    Handler student(Handler handler) =>
        Pipeline().addMiddleware(requireAuth(jwtSecret)).addHandler(handler);

    return Router()
      ..get('/', _list)
      ..get('/mine', organizer(_mine))
      ..get('/<id>', _getOne)
      ..put('/<id>', organizer(_update))
      ..delete('/<id>', organizer(_delete))
      ..get('/<id>/attendees', organizer(_attendees))
      ..post('/', organizer(_create))
      ..post('/<id>/rsvp', student(_rsvp))
      ..delete('/<id>/rsvp', student(_cancelRsvp))
      ..post('/<id>/checkin', organizer(_checkIn))
      ..put('/<id>/favorite', student(_addFavorite))
      ..delete('/<id>/favorite', student(_removeFavorite));
  }

  Future<Response> _list(Request request) async {
    final query = request.url.queryParameters;
    final where = <String>["e.status = 'published'"];
    final parameters = <String, Object?>{};

    final category = query['category'];
    if (category != null && category.isNotEmpty) {
      where.add('e.category = @category');
      parameters['category'] = category;
    }

    final clubId = query['club_id'];
    if (clubId != null && clubId.isNotEmpty) {
      where.add('e.club_id = @clubId');
      parameters['clubId'] = requireUuid(clubId, field: 'club_id');
    }

    final search = query['search']?.trim();
    if (search != null && search.isNotEmpty) {
      where.add('(e.title ILIKE @search OR e.description ILIKE @search)');
      parameters['search'] = '%$search%';
    }

    final rows = await db.query(
      '$_eventSelect WHERE ${where.join(' AND ')} ORDER BY e.starts_at',
      parameters: parameters,
    );
    return jsonResponse(rowsToJson(rows.map((row) => row.toColumnMap())));
  }

  Future<Response> _getOne(Request request) async {
    final id = requireUuid(request.params['id']);
    final rows = await db.query(
      '$_eventSelect WHERE e.id = @id',
      parameters: {'id': id},
    );
    if (rows.isEmpty) throw ApiException(404, 'Event not found');
    return jsonResponse(rowToJson(rows.first.toColumnMap()));
  }

  /// Events the caller can manage (their club's events), including drafts.
  Future<Response> _mine(Request request) async {
    final user = request.authUser;
    final rows = await db.query(
      '''
      SELECT e.id, e.title, e.description, e.category, e.location,
             e.starts_at, e.ends_at, e.capacity, e.cover_url, e.status,
             e.club_id, c.name AS club_name, e.created_at,
             (SELECT count(*)::int FROM rsvps r
               WHERE r.event_id = e.id AND r.status = 'going') AS going_count,
             (SELECT count(*)::int FROM rsvps r
               WHERE r.event_id = e.id AND r.checked_in_at IS NOT NULL) AS checked_in_count
      FROM events e
      JOIN clubs c ON c.id = e.club_id
      WHERE e.club_id = (SELECT club_id FROM users WHERE id = @userId)
         OR e.created_by = @userId
      ORDER BY e.starts_at DESC
      ''',
      parameters: {'userId': user.id},
    );
    return jsonResponse(rowsToJson(rows.map((row) => row.toColumnMap())));
  }

  Future<Response> _create(Request request) async {
    final user = request.authUser;
    final body = await readJsonBody(request);
    final input = _parseEventInput(body);

    String? clubId;
    final clubIdRaw = body['club_id'];
    if (clubIdRaw == null) {
      final rows = await db.query(
        'SELECT club_id FROM users WHERE id = @id',
        parameters: {'id': user.id},
      );
      clubId = rows.first.toColumnMap()['club_id'] as String?;
      if (clubId == null) {
        throw ApiException(400, 'Provide club_id or assign a club to your account');
      }
    } else {
      clubId = requireUuid(clubIdRaw as String?, field: 'club_id');
    }

    final rows = await db.query(
      '''
      INSERT INTO events
        (club_id, created_by, title, description, category, location,
         starts_at, ends_at, capacity, cover_url)
      VALUES
        (@clubId, @createdBy, @title, @description, @category, @location,
         @startsAt, @endsAt, @capacity, @coverUrl)
      RETURNING id, title, description, category, location, starts_at,
                ends_at, capacity, cover_url, status, club_id, created_at
      ''',
      parameters: {
        'clubId': clubId,
        'createdBy': user.id,
        'title': input.title,
        'description': input.description,
        'category': input.category,
        'location': input.location,
        'startsAt': input.startsAt,
        'endsAt': input.endsAt,
        'capacity': input.capacity,
        'coverUrl': input.coverUrl,
      },
    );
    return jsonResponse(rowToJson(rows.first.toColumnMap()), status: 201);
  }

  Future<Response> _update(Request request) async {
    final user = request.authUser;
    final id = requireUuid(request.params['id']);
    final body = await readJsonBody(request);

    final existing = await db.query(
      'SELECT club_id FROM events WHERE id = @id',
      parameters: {'id': id},
    );
    if (existing.isEmpty) throw ApiException(404, 'Event not found');
    await _requireClubAccess(
      user,
      existing.first.toColumnMap()['club_id'] as String,
    );

    final input = _parseEventInput(body);
    final rows = await db.query(
      '''
      UPDATE events SET
        title = @title, description = @description, category = @category,
        location = @location, starts_at = @startsAt, ends_at = @endsAt,
        capacity = @capacity, cover_url = @coverUrl
      WHERE id = @id
      RETURNING id, title, description, category, location, starts_at,
                ends_at, capacity, cover_url, status, club_id, created_at
      ''',
      parameters: {
        'id': id,
        'title': input.title,
        'description': input.description,
        'category': input.category,
        'location': input.location,
        'startsAt': input.startsAt,
        'endsAt': input.endsAt,
        'capacity': input.capacity,
        'coverUrl': input.coverUrl,
      },
    );
    return jsonResponse(rowToJson(rows.first.toColumnMap()));
  }

  Future<Response> _delete(Request request) async {
    final user = request.authUser;
    final id = requireUuid(request.params['id']);

    final existing = await db.query(
      'SELECT club_id FROM events WHERE id = @id',
      parameters: {'id': id},
    );
    if (existing.isEmpty) throw ApiException(404, 'Event not found');
    await _requireClubAccess(
      user,
      existing.first.toColumnMap()['club_id'] as String,
    );

    await db.query('DELETE FROM events WHERE id = @id', parameters: {'id': id});
    return jsonResponse({'deleted': true});
  }

  Future<Response> _attendees(Request request) async {
    final user = request.authUser;
    final eventId = requireUuid(request.params['id']);

    final existing = await db.query(
      'SELECT club_id FROM events WHERE id = @id',
      parameters: {'id': eventId},
    );
    if (existing.isEmpty) throw ApiException(404, 'Event not found');
    await _requireClubAccess(
      user,
      existing.first.toColumnMap()['club_id'] as String,
    );

    final rows = await db.query(
      '''
      SELECT r.id, u.name, u.email, r.status, r.checked_in_at, r.created_at
      FROM rsvps r
      JOIN users u ON u.id = r.user_id
      WHERE r.event_id = @eventId
      ORDER BY r.created_at
      ''',
      parameters: {'eventId': eventId},
    );
    return jsonResponse(rowsToJson(rows.map((row) => row.toColumnMap())));
  }

  Future<Response> _rsvp(Request request) async {
    final user = request.authUser;
    final eventId = requireUuid(request.params['id']);

    final eventRows = await db.query(
      'SELECT id, capacity, starts_at, status FROM events WHERE id = @id',
      parameters: {'id': eventId},
    );
    if (eventRows.isEmpty) throw ApiException(404, 'Event not found');

    final event = eventRows.first.toColumnMap();
    if (event['status'] != 'published') {
      throw ApiException(400, 'This event is not open for RSVP');
    }
    if ((event['starts_at'] as DateTime).isBefore(DateTime.now())) {
      throw ApiException(400, 'This event has already started');
    }

    final existingRows = await db.query(
      'SELECT status FROM rsvps WHERE event_id = @eventId AND user_id = @userId',
      parameters: {'eventId': eventId, 'userId': user.id},
    );
    final existingStatus = existingRows.isEmpty
        ? null
        : existingRows.first.toColumnMap()['status'] as String;

    var status = 'going';
    final capacity = event['capacity'] as int?;
    if (capacity != null && existingStatus != 'going') {
      final countRows = await db.query(
        "SELECT count(*)::int AS going FROM rsvps WHERE event_id = @eventId AND status = 'going'",
        parameters: {'eventId': eventId},
      );
      final going = countRows.first.toColumnMap()['going'] as int;
      if (going >= capacity) status = 'waitlist';
    }

    final rows = await db.query(
      '''
      INSERT INTO rsvps (event_id, user_id, status)
      VALUES (@eventId, @userId, @status)
      ON CONFLICT (event_id, user_id)
      DO UPDATE SET status = EXCLUDED.status
      RETURNING id, event_id, status, qr_token, checked_in_at, created_at
      ''',
      parameters: {'eventId': eventId, 'userId': user.id, 'status': status},
    );
    return jsonResponse(rowToJson(rows.first.toColumnMap()));
  }

  Future<Response> _cancelRsvp(Request request) async {
    final user = request.authUser;
    final eventId = requireUuid(request.params['id']);

    final rows = await db.query(
      '''
      UPDATE rsvps SET status = 'cancelled'
      WHERE event_id = @eventId AND user_id = @userId AND status <> 'cancelled'
      RETURNING id
      ''',
      parameters: {'eventId': eventId, 'userId': user.id},
    );
    if (rows.isEmpty) throw ApiException(404, 'No active RSVP for this event');
    return jsonResponse({'cancelled': true});
  }

  Future<Response> _checkIn(Request request) async {
    final eventId = requireUuid(request.params['id']);
    final body = await readJsonBody(request);
    final code = requireUuid(body['code'] as String?, field: 'code');

    final rows = await db.query(
      '''
      UPDATE rsvps r
      SET checked_in_at = COALESCE(r.checked_in_at, now())
      FROM users u
      WHERE r.event_id = @eventId AND r.qr_token = @code AND u.id = r.user_id
      RETURNING r.id, r.checked_in_at,
                u.name AS attendee_name, u.email AS attendee_email
      ''',
      parameters: {'eventId': eventId, 'code': code},
    );
    if (rows.isEmpty) throw ApiException(404, 'No ticket found for this code');
    return jsonResponse(rowToJson(rows.first.toColumnMap()));
  }

  Future<Response> _addFavorite(Request request) async {
    final user = request.authUser;
    final eventId = requireUuid(request.params['id']);

    final exists = await db.query(
      'SELECT id FROM events WHERE id = @id',
      parameters: {'id': eventId},
    );
    if (exists.isEmpty) throw ApiException(404, 'Event not found');

    await db.query(
      '''
      INSERT INTO favorites (user_id, event_id)
      VALUES (@userId, @eventId)
      ON CONFLICT DO NOTHING
      ''',
      parameters: {'userId': user.id, 'eventId': eventId},
    );
    return jsonResponse({'favorited': true});
  }

  Future<Response> _removeFavorite(Request request) async {
    final user = request.authUser;
    final eventId = requireUuid(request.params['id']);
    await db.query(
      'DELETE FROM favorites WHERE user_id = @userId AND event_id = @eventId',
      parameters: {'userId': user.id, 'eventId': eventId},
    );
    return jsonResponse({'favorited': false});
  }

  /// Organizers may only manage their own club's events; admins manage all.
  Future<void> _requireClubAccess(AuthUser user, String clubId) async {
    if (user.role == 'admin') return;
    final rows = await db.query(
      'SELECT club_id FROM users WHERE id = @id',
      parameters: {'id': user.id},
    );
    final ownClub = rows.first.toColumnMap()['club_id'] as String?;
    if (ownClub != clubId) {
      throw ApiException(403, 'You can only manage events of your own club');
    }
  }

  _EventInput _parseEventInput(Map<String, dynamic> body) {
    final title = (body['title'] as String?)?.trim() ?? '';
    if (title.isEmpty) throw ApiException(400, 'title is required');

    final startsAt = DateTime.tryParse(body['starts_at'] as String? ?? '');
    if (startsAt == null) {
      throw ApiException(400, 'starts_at must be an ISO-8601 date-time');
    }

    DateTime? endsAt;
    final endsAtRaw = body['ends_at'] as String?;
    if (endsAtRaw != null && endsAtRaw.isNotEmpty) {
      endsAt = DateTime.tryParse(endsAtRaw);
      if (endsAt == null) {
        throw ApiException(400, 'ends_at must be an ISO-8601 date-time');
      }
    }

    final category = (body['category'] as String?) ?? 'other';
    if (!_categories.contains(category)) {
      throw ApiException(400, 'category must be one of: ${_categories.join(', ')}');
    }

    int? capacity;
    final capacityRaw = body['capacity'];
    if (capacityRaw != null) {
      if (capacityRaw is! num) throw ApiException(400, 'capacity must be a number');
      capacity = capacityRaw.toInt();
      if (capacity <= 0) throw ApiException(400, 'capacity must be positive');
    }

    return _EventInput(
      title: title,
      description: (body['description'] as String?) ?? '',
      category: category,
      location: (body['location'] as String?) ?? '',
      startsAt: startsAt.toUtc(),
      endsAt: endsAt?.toUtc(),
      capacity: capacity,
      coverUrl: body['cover_url'] as String?,
    );
  }
}

class _EventInput {
  const _EventInput({
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.startsAt,
    this.endsAt,
    this.capacity,
    this.coverUrl,
  });

  final String title;
  final String description;
  final String category;
  final String location;
  final DateTime startsAt;
  final DateTime? endsAt;
  final int? capacity;
  final String? coverUrl;
}
