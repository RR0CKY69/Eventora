import 'package:campus_connect/app.dart';
import 'package:campus_connect/core/storage/token_storage.dart';
import 'package:campus_connect/features/auth/models/user.dart';
import 'package:campus_connect/features/auth/providers/auth_providers.dart';
import 'package:campus_connect/features/clubs/providers/clubs_providers.dart';
import 'package:campus_connect/features/events/models/event.dart';
import 'package:campus_connect/features/events/models/ticket.dart';
import 'package:campus_connect/features/events/providers/events_providers.dart';
import 'package:campus_connect/features/organizer/providers/organizer_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final demoEvent = Event(
  id: '10000000-0000-4000-8000-000000000001',
  title: 'Intro to Flutter Workshop',
  description: 'Build your first cross-platform app.',
  category: 'tech',
  location: 'Engineering Hall 204',
  startsAt: DateTime.now().add(const Duration(days: 3)),
  clubName: 'ACM Student Chapter',
  goingCount: 12,
);

User demoUser({String role = 'student', String name = 'Tess Tester'}) => User(
      id: '11111111-1111-4111-8111-111111111111',
      name: name,
      email: 'tess@campus.edu',
      role: role,
    );

Future<void> pumpEventoraApp(
  WidgetTester tester, {
  String role = 'student',
  Size size = const Size(412, 915),
  bool authenticated = true,
  List<Event>? events,
  List<Event>? organizerEvents,
  List<Ticket> tickets = const [],
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({'onboarding_seen': true});
  final prefs = await SharedPreferences.getInstance();
  final storage = TokenStorage(prefs, useSecureStorage: false);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        tokenStorageProvider.overrideWithValue(storage),
        sessionRefreshEnabledProvider.overrideWithValue(false),
        initialSessionProvider.overrideWithValue(
          authenticated
              ? StoredSession(token: 'test-token', user: demoUser(role: role).toJson())
              : StoredSession.empty,
        ),
        eventsProvider.overrideWith((ref) async => events ?? [demoEvent]),
        eventDetailsProvider.overrideWith((ref, id) async => demoEvent),
        ticketsProvider.overrideWith((ref) async => tickets),
        favoritesProvider.overrideWith((ref) async => []),
        followedClubsProvider.overrideWith((ref) async => []),
        clubsProvider.overrideWith((ref) async => []),
        organizerEventsProvider
            .overrideWith((ref) async => organizerEvents ?? [demoEvent]),
        ...overrides,
      ],
      child: const CampusConnectApp(),
    ),
  );
  await tester.pumpAndSettle();
}
