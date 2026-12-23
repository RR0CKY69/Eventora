import '../../../core/api/api_client.dart';
import '../../events/models/event.dart';
import '../models/attendee.dart';

class OrganizerRepository {
  OrganizerRepository(this._api);

  final ApiClient _api;

  Future<List<Event>> myEvents() async {
    final json = await _api.get('/events/mine');
    return (json as List<dynamic>)
        .map((item) => Event.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Event> create(Map<String, dynamic> body) async {
    final json = await _api.post('/events', body: body);
    return Event.fromJson(json as Map<String, dynamic>);
  }

  Future<Event> update(String id, Map<String, dynamic> body) async {
    final json = await _api.put('/events/$id', body: body);
    return Event.fromJson(json as Map<String, dynamic>);
  }

  Future<void> delete(String id) => _api.delete('/events/$id');

  Future<List<Attendee>> attendees(String eventId) async {
    final json = await _api.get('/events/$eventId/attendees');
    return (json as List<dynamic>)
        .map((item) => Attendee.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> checkIn(String eventId, String code) async {
    final json =
        await _api.post('/events/$eventId/checkin', body: {'code': code});
    return json as Map<String, dynamic>;
  }
}
