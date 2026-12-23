import 'package:campus_connect/features/auth/models/user.dart';
import 'package:campus_connect/features/events/models/event.dart';
import 'package:campus_connect/features/events/models/ticket.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _eventJson({int going = 12, int? capacity = 40}) => {
      'id': '10000000-0000-4000-8000-000000000001',
      'title': 'Intro to Flutter Workshop',
      'description': 'Build your first app.',
      'category': 'tech',
      'location': 'Engineering Hall 204',
      'starts_at': '2026-12-26T16:07:00.000Z',
      'ends_at': null,
      'capacity': capacity,
      'cover_url': null,
      'club_name': 'ACM Student Chapter',
      'going_count': going,
      'status': 'published',
    };

void main() {
  group('Event', () {
    test('fromJson maps API fields', () {
      final event = Event.fromJson(_eventJson());
      expect(event.title, 'Intro to Flutter Workshop');
      expect(event.clubName, 'ACM Student Chapter');
      expect(event.capacity, 40);
      expect(event.goingCount, 12);
      expect(event.startsAt.isUtc, isTrue);
      expect(event.endsAt, isNull);
      expect(event.isFull, isFalse);
    });

    test('isFull is true when capacity is reached', () {
      final event = Event.fromJson(_eventJson(going: 5, capacity: 5));
      expect(event.isFull, isTrue);
    });

    test('isFull is false without a capacity', () {
      final event = Event.fromJson(_eventJson(going: 500, capacity: null));
      expect(event.isFull, isFalse);
    });
  });

  group('Ticket', () {
    test('fromJson parses the QR token and status', () {
      final ticket = Ticket.fromJson({
        'id': 't1',
        'event_id': 'e1',
        'title': 'Flutter Workshop',
        'status': 'going',
        'qr_token': 'deadbeef-dead-4ead-8ead-deadbeef0001',
        'starts_at': '2026-12-26T16:07:00.000Z',
        'location': 'Hall 204',
        'club_name': 'ACM',
        'category': 'tech',
        'checked_in_at': null,
      });
      expect(ticket.qrToken, 'deadbeef-dead-4ead-8ead-deadbeef0001');
      expect(ticket.isCheckedIn, isFalse);
      expect(ticket.isWaitlist, isFalse);
    });

    test('waitlist and checked-in states', () {
      final ticket = Ticket.fromJson({
        'id': 't2',
        'event_id': 'e1',
        'title': 'Robotics',
        'status': 'waitlist',
        'qr_token': 'deadbeef-dead-4ead-8ead-deadbeef0002',
        'starts_at': '2026-12-26T16:07:00.000Z',
        'location': 'Lab',
        'club_name': 'Robotics Society',
        'checked_in_at': '2026-12-26T16:10:00.000Z',
      });
      expect(ticket.isWaitlist, isTrue);
      expect(ticket.isCheckedIn, isTrue);
    });
  });

  group('User', () {
    test('fromJson defaults the role to student', () {
      final user = User.fromJson({
        'id': 'u1',
        'name': 'Sam Student',
        'email': 'sam@campus.edu',
      });
      expect(user.role, 'student');
      expect(user.isOrganizer, isFalse);
    });

    test('organizer and admin are organizer-capable', () {
      expect(
        User.fromJson(
          {'id': 'u1', 'name': 'O', 'email': 'o@campus.edu', 'role': 'organizer'},
        ).isOrganizer,
        isTrue,
      );
      expect(
        User.fromJson(
          {'id': 'u2', 'name': 'A', 'email': 'a@campus.edu', 'role': 'admin'},
        ).isOrganizer,
        isTrue,
      );
    });
  });
}
