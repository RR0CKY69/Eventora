import 'package:campus_connect/core/api/api_client.dart';
import 'package:campus_connect/core/api/api_exception.dart';
import 'package:campus_connect/core/widgets/app_avatar.dart';
import 'package:campus_connect/features/auth/data/auth_repository.dart';
import 'package:campus_connect/features/auth/models/user.dart';
import 'package:campus_connect/features/auth/providers/auth_providers.dart';
import 'package:campus_connect/features/events/models/event.dart';
import 'package:campus_connect/features/events/models/ticket.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

class _FailingAuthRepository extends AuthRepository {
  _FailingAuthRepository() : super(ApiClient(baseUrl: 'http://localhost'));

  @override
  Future<User> updateProfile({String? name, String? avatarUrl}) async {
    throw ApiException(404, 'Route not found');
  }
}

final _otherEvent = Event(
  id: '10000000-0000-4000-8000-000000000002',
  title: 'Golden Hour Photo Walk',
  description: 'Campus photo walk.',
  category: 'social',
  location: 'Main Quad',
  startsAt: DateTime.now().add(const Duration(days: 5)),
  clubName: 'Photography Club',
  goingCount: 4,
);

void main() {
  testWidgets('new student has no registered events and no tickets',
      (tester) async {
    await pumpEventoraApp(tester);
    expect(find.text('Registered'), findsNothing);

    await tester.tap(find.text('Tickets'));
    await tester.pumpAndSettle();
    expect(find.text('No tickets yet'), findsOneWidget);
  });

  testWidgets('an RSVP marks only its own event as registered',
      (tester) async {
    await pumpEventoraApp(
      tester,
      events: [demoEvent, _otherEvent],
      tickets: [
        Ticket(
          id: 't1',
          eventId: demoEvent.id,
          title: demoEvent.title,
          status: 'going',
          qrToken: 'deadbeef-dead-4ead-8ead-deadbeef0001',
          startsAt: demoEvent.startsAt,
          location: demoEvent.location,
          clubName: demoEvent.clubName,
        ),
      ],
    );
    // Two events visible, only one has an RSVP.
    expect(find.text('Registered'), findsOneWidget);
  });

  testWidgets('new organizer sees the welcome empty state', (tester) async {
    await pumpEventoraApp(
      tester,
      role: 'organizer',
      organizerEvents: [],
    );
    expect(find.text('Welcome to Eventora!'), findsOneWidget);
    expect(find.text('Create Your First Event'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('Attendance Rate'), findsOneWidget);
  });

  testWidgets('avatar opens the account menu on mobile', (tester) async {
    await pumpEventoraApp(tester);
    await tester.tap(find.byType(AppAvatar).first);
    await tester.pumpAndSettle();

    expect(find.text('View profile'), findsOneWidget);
    expect(find.text('Edit profile'), findsOneWidget);
    expect(find.text('Account settings'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('profile update failure shows a helpful message',
      (tester) async {
    await pumpEventoraApp(
      tester,
      overrides: [
        authRepositoryProvider.overrideWithValue(_FailingAuthRepository()),
      ],
    );
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'New Name');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(find.textContaining('not available on this server'), findsOneWidget);
  });
}
