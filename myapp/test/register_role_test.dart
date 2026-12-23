import 'package:campus_connect/core/api/api_client.dart';
import 'package:campus_connect/features/auth/data/auth_repository.dart';
import 'package:campus_connect/features/auth/models/user.dart';
import 'package:campus_connect/features/auth/providers/auth_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

class _CapturingAuthRepository extends AuthRepository {
  _CapturingAuthRepository() : super(ApiClient(baseUrl: 'http://localhost'));

  String? lastRole;

  @override
  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    String role = 'student',
  }) async {
    lastRole = role;
    return AuthResult(
      token: 'test-token',
      user: User(
        id: '22222222-2222-4222-8222-222222222222',
        name: name,
        email: email,
        role: role,
      ),
    );
  }
}

Future<void> _openRegister(WidgetTester tester) async {
  await tester.tap(find.text('Register'));
  await tester.pumpAndSettle();
}

Future<void> _fillAndSubmit(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), 'Org Person');
  await tester.enterText(find.byType(TextFormField).at(1), 'org@campus.edu');
  await tester.enterText(find.byType(TextFormField).at(2), 'password123');
  await tester.tap(find.text('Create account'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('registration defaults to the student role', (tester) async {
    final fake = _CapturingAuthRepository();
    await pumpEventoraApp(
      tester,
      authenticated: false,
      overrides: [authRepositoryProvider.overrideWithValue(fake)],
    );

    await _openRegister(tester);
    expect(find.text('Create your Eventora account'), findsOneWidget);
    expect(find.text('Student'), findsOneWidget);
    expect(find.text('Organizer'), findsOneWidget);

    await _fillAndSubmit(tester);
    expect(fake.lastRole, 'student');
  });

  testWidgets('selecting organizer registers an organizer account',
      (tester) async {
    final fake = _CapturingAuthRepository();
    await pumpEventoraApp(
      tester,
      authenticated: false,
      overrides: [authRepositoryProvider.overrideWithValue(fake)],
    );

    await _openRegister(tester);
    await tester.tap(find.text('Organizer'));
    await tester.pumpAndSettle();

    await _fillAndSubmit(tester);
    expect(fake.lastRole, 'organizer');
    // Organizers land in the organizer experience.
    expect(find.text('Organizer Dashboard'), findsOneWidget);
  });
}
