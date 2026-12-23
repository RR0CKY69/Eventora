import 'package:campus_connect/core/router/app_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('student lands on the student discover page', (tester) async {
    await pumpEventoraApp(tester);
    expect(find.text('Featured this week'), findsOneWidget);
    expect(find.text('Organizer Dashboard'), findsNothing);
  });

  testWidgets('organizer lands on the organizer dashboard', (tester) async {
    await pumpEventoraApp(tester, role: 'organizer');
    expect(find.text('Organizer Dashboard'), findsOneWidget);
    expect(find.text('Featured this week'), findsNothing);
  });

  testWidgets('student cannot open organizer routes', (tester) async {
    await pumpEventoraApp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    container.read(routerProvider).go('/organizer/dashboard');
    await tester.pumpAndSettle();

    expect(find.text('Organizer Dashboard'), findsNothing);
    expect(find.text('Featured this week'), findsOneWidget);
  });

  testWidgets('organizer cannot open student-only routes', (tester) async {
    await pumpEventoraApp(tester, role: 'organizer');
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    container.read(routerProvider).go('/discover');
    await tester.pumpAndSettle();

    expect(find.text('Organizer Dashboard'), findsOneWidget);
    expect(find.text('Featured this week'), findsNothing);
  });

  testWidgets('logout clears the session and returns to login',
      (tester) async {
    await pumpEventoraApp(
      tester,
      size: const Size(1440, 900),
    );
    await tester.tap(find.text('Tess Tester'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Featured this week'), findsNothing);
  });
}
