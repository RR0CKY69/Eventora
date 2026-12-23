import 'package:campus_connect/app.dart';
import 'package:campus_connect/core/storage/token_storage.dart';
import 'package:campus_connect/features/auth/models/user.dart';
import 'package:campus_connect/features/auth/providers/auth_providers.dart';
import 'package:campus_connect/features/clubs/providers/clubs_providers.dart';
import 'package:campus_connect/features/events/models/event.dart';
import 'package:campus_connect/features/events/providers/events_providers.dart';
import 'package:campus_connect/features/organizer/providers/organizer_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _demoEvent = Event(
  id: '10000000-0000-4000-8000-000000000001',
  title: 'Intro to Flutter Workshop',
  description: 'Build your first cross-platform app.',
  category: 'tech',
  location: 'Engineering Hall 204',
  startsAt: DateTime.now().add(const Duration(days: 3)),
  clubName: 'ACM Student Chapter',
  goingCount: 12,
);

Future<void> _pumpApp(
  WidgetTester tester, {
  String role = 'student',
  Size size = const Size(412, 915),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({'onboarding_seen': true});
  final prefs = await SharedPreferences.getInstance();
  final storage = TokenStorage(prefs, useSecureStorage: false);
  final user = User(
    id: '11111111-1111-4111-8111-111111111111',
    name: 'Tess Tester',
    email: 'tess@campus.edu',
    role: role,
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        tokenStorageProvider.overrideWithValue(storage),
        initialSessionProvider.overrideWithValue(
          StoredSession(token: 'test-token', user: user.toJson()),
        ),
        eventsProvider.overrideWith((ref) async => [_demoEvent]),
        ticketsProvider.overrideWith((ref) async => []),
        favoritesProvider.overrideWith((ref) async => []),
        followedClubsProvider.overrideWith((ref) async => []),
        clubsProvider.overrideWith((ref) async => []),
        organizerEventsProvider.overrideWith((ref) async => [_demoEvent]),
      ],
      child: const CampusConnectApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('phone: student shell shows bottom navigation and discover',
      (tester) async {
    await _pumpApp(tester);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Featured this week'), findsOneWidget);
    expect(find.text('Intro to Flutter Workshop'), findsWidgets);
  });

  testWidgets('desktop: student shell shows the sidebar', (tester) async {
    await _pumpApp(tester, size: const Size(1440, 900));
    expect(find.text('Eventora'), findsOneWidget);
    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('My Tickets'), findsOneWidget);
    expect(find.text('Featured this week'), findsOneWidget);
  });

  testWidgets('phone: organizer opens the dashboard from the nav',
      (tester) async {
    await _pumpApp(tester, role: 'organizer');
    // The student nav exposes Create for organizers; the organizer shell is
    // reachable from there.
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Organizer Dashboard'), findsOneWidget);
    expect(find.text('Total Registrations'), findsOneWidget);
  });

  testWidgets('desktop: organizer shell shows sidebar and dashboard',
      (tester) async {
    await _pumpApp(tester, role: 'organizer', size: const Size(1440, 900));
    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Switch to Student'), findsOneWidget);
    expect(find.text('Organizer Dashboard'), findsOneWidget);
    expect(find.text('Attendance Rate'), findsOneWidget);
  });

  testWidgets('no layout overflows on small phone sizes', (tester) async {
    for (final size in const [
      Size(320, 568),
      Size(360, 640),
      Size(414, 896),
    ]) {
      await _pumpApp(tester, size: size);
      expect(tester.takeException(), isNull, reason: 'size $size');
    }
  });
}
