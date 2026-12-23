import 'package:campus_connect/core/router/app_router.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('back from event details returns to the events list',
      (tester) async {
    await pumpEventoraApp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    container.read(routerProvider).go('/events');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Intro to Flutter Workshop').first);
    await tester.pumpAndSettle();
    expect(find.text('About this event'), findsOneWidget);

    await tester.tap(find.text('Back to events'));
    await tester.pumpAndSettle();
    expect(find.text('All events'), findsOneWidget);
  });

  testWidgets('back on a secondary tab returns to the home tab',
      (tester) async {
    await pumpEventoraApp(tester);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Your account and campus activity.'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Featured this week'), findsOneWidget);
  });

  testWidgets('single back on home warns, double back exits', (tester) async {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call.method);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await pumpEventoraApp(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Press back again to exit Eventora.'), findsOneWidget);
    expect(calls, isNot(contains('SystemNavigator.pop')));

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(calls, contains('SystemNavigator.pop'));
  });

  testWidgets('unsaved event form asks before discarding', (tester) async {
    await pumpEventoraApp(tester, role: 'organizer');
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    container.read(routerProvider).go('/organizer/events/new');
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).first,
      'My unsaved event',
    );
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);

    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Create Event'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('My Events'), findsOneWidget);
  });
}
