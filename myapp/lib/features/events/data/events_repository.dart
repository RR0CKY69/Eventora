import '../../../core/api/api_client.dart';
import '../models/event.dart';
import '../models/ticket.dart';

class EventsRepository {
  EventsRepository(this._api);

  final ApiClient _api;

  Future<List<Event>> list() async {
    final json = await _api.get('/events');
    return (json as List<dynamic>)
        .map((item) => Event.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Event> byId(String id) async {
    final json = await _api.get('/events/$id');
    return Event.fromJson(json as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> rsvp(String eventId) async {
    final json = await _api.post('/events/$eventId/rsvp');
    return json as Map<String, dynamic>;
  }

  Future<void> cancelRsvp(String eventId) async {
    await _api.delete('/events/$eventId/rsvp');
  }

  Future<List<Ticket>> myTickets() async {
    final json = await _api.get('/auth/me/rsvps');
    return (json as List<dynamic>)
        .map((item) => Ticket.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Event>> favorites() async {
    final json = await _api.get('/auth/me/favorites');
    return (json as List<dynamic>)
        .map((item) => Event.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> setFavorite(String eventId, {required bool favorite}) async {
    if (favorite) {
      await _api.put('/events/$eventId/favorite');
    } else {
      await _api.delete('/events/$eventId/favorite');
    }
  }
}
