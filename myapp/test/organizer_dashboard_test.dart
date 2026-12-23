import 'package:campus_connect/core/theme/app_theme.dart';
import 'package:campus_connect/features/events/models/event.dart';
import 'package:campus_connect/features/organizer/providers/organizer_providers.dart';
import 'package:campus_connect/features/organizer/screens/dashboard_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('organizer dashboard renders', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          organizerEventsProvider.overrideWith(
            (ref) async => const <Event>[],
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const OrganizerDashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Organizer Dashboard'), findsOneWidget);
  });
}
