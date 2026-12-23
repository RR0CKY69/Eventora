import 'package:campus_connect_server/src/api.dart';
import 'package:test/test.dart';

void main() {
  group('requireUuid', () {
    test('accepts a valid UUID', () {
      const id = '6f0a1c2e-8b1d-4c3f-9a2e-1d2c3b4a5e6f';
      expect(requireUuid(id), id);
    });

    test('rejects null and malformed values', () {
      expect(() => requireUuid(null), throwsA(isA<ApiException>()));
      expect(() => requireUuid('not-a-uuid'), throwsA(isA<ApiException>()));
    });
  });

  group('rowToJson', () {
    test('serializes DateTime to ISO-8601', () {
      final json = rowToJson({
        'id': 'abc',
        'starts_at': DateTime.utc(2026, 5, 1, 18, 30),
      });
      expect(json['id'], 'abc');
      expect(json['starts_at'], '2026-05-01T18:30:00.000Z');
    });
  });
}
