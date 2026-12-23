import 'package:campus_connect/core/api/api_client.dart';
import 'package:campus_connect/features/auth/data/auth_repository.dart';
import 'package:campus_connect/features/auth/models/user.dart';
import 'package:campus_connect/features/auth/providers/auth_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository() : super(ApiClient(baseUrl: 'http://localhost'));

  String? lastUpdatedName;

  @override
  Future<User> updateProfile({String? name, String? avatarUrl}) async {
    lastUpdatedName = name;
    return demoUser(name: name ?? 'Tess Tester');
  }
}

void main() {
  testWidgets('editing the profile name updates the UI everywhere',
      (tester) async {
    final fake = _FakeAuthRepository();
    await pumpEventoraApp(
      tester,
      overrides: [authRepositoryProvider.overrideWithValue(fake)],
    );

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Tess Tester'), findsWidgets);

    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, 'Renamed Tess');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(fake.lastUpdatedName, 'Renamed Tess');
    expect(find.text('Renamed Tess'), findsWidgets);
    expect(find.text('Profile updated.'), findsOneWidget);
  });
}
