import 'package:campus_connect/core/utils/formatters.dart';
import 'package:campus_connect/core/widgets/error_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatEventDate renders a readable date', () {
    final formatted = formatEventDate(DateTime(2026, 5, 1, 18, 30));
    expect(formatted, 'May 1, 2026 · 18:30');
  });

  testWidgets('ErrorState shows the message and retry button', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: ErrorState(
          message: 'Could not reach the server',
          onRetry: () => retried = true,
        ),
      ),
    );

    expect(find.text('Could not reach the server'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retried, isTrue);
  });
}
