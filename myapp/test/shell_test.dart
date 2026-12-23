import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('phone: student shell shows bottom navigation and discover',
      (tester) async {
    await pumpEventoraApp(tester);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Featured this week'), findsOneWidget);
    expect(find.text('Intro to Flutter Workshop'), findsWidgets);
  });

  testWidgets('desktop: student shell shows the sidebar', (tester) async {
    await pumpEventoraApp(tester, size: const Size(1440, 900));
    expect(find.text('Eventora'), findsOneWidget);
    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('My Tickets'), findsOneWidget);
  });

  testWidgets('phone: organizer lands on the dashboard and can browse events',
      (tester) async {
    await pumpEventoraApp(tester, role: 'organizer');
    expect(find.text('Organizer Dashboard'), findsOneWidget);

    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(find.text('My Events'), findsOneWidget);
  });

  testWidgets('desktop: organizer shell shows sidebar and dashboard',
      (tester) async {
    await pumpEventoraApp(tester, role: 'organizer', size: const Size(1440, 900));
    expect(find.text('Attendees'), findsOneWidget);
    expect(find.text('Organizer Dashboard'), findsOneWidget);
    expect(find.text('Attendance Rate'), findsOneWidget);
  });

  testWidgets('no layout overflows on small phone sizes', (tester) async {
    for (final size in const [
      Size(320, 568),
      Size(360, 640),
      Size(390, 844),
      Size(414, 896),
    ]) {
      await pumpEventoraApp(tester, size: size);
      expect(tester.takeException(), isNull, reason: 'size $size');
    }
  });

  testWidgets('organizer content respects the status bar inset',
      (tester) async {
    tester.view.padding = const FakeViewPadding(top: 24);
    await pumpEventoraApp(tester, role: 'organizer');
    final header = tester.getTopLeft(find.text('Organizer Dashboard'));
    expect(header.dy, greaterThanOrEqualTo(24));
  });
}
