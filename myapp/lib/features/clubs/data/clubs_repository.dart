import '../../../core/api/api_client.dart';
import '../models/club.dart';

class ClubsRepository {
  ClubsRepository(this._api);

  final ApiClient _api;

  Future<List<Club>> list() async {
    final json = await _api.get('/clubs');
    return (json as List<dynamic>)
        .map((item) => Club.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Club>> followed() async {
    final json = await _api.get('/auth/me/clubs');
    return (json as List<dynamic>)
        .map((item) => Club.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> setFollowing(String clubId, {required bool following}) async {
    if (following) {
      await _api.post('/clubs/$clubId/follow');
    } else {
      await _api.delete('/clubs/$clubId/follow');
    }
  }
}
