import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:remoteward_feedback/main.dart' as app;

/// Drives the whole collector in preview mode. Used both as a smoke test and
/// as the script for the demo recording.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('walks sign-in, the three steps and the thank-you screen',
      (WidgetTester tester) async {
    await app.main();
    await tester.pumpAndSettle(const Duration(seconds: 3));

    expect(find.text('Continue with Google'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.tap(find.text('Continue in preview mode'));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('Who is reporting?'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('field-name')), 'Abhijeet Ambi');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(
        find.byKey(const Key('field-email')), 'abhijeet@example.com');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(
        find.byKey(const Key('field-contact')), '+91 98765 43210');
    await tester.pump(const Duration(milliseconds: 700));
    await tester.tap(find.byKey(const Key('continue-details')));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('What went wrong?'), findsOneWidget);
    await tester.tap(find.text('UI / UX'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.enterText(find.byKey(const Key('field-title')),
        'Export button is hard to find');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(find.byKey(const Key('field-description')),
        'The CSV export sits at the bottom of the saved list with no shortcut '
        'from the form, so it takes four taps to reach.');
    await tester.pump(const Duration(milliseconds: 800));
    await tester.tap(find.byKey(const Key('continue-issue')));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('Add evidence'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.tap(find.byKey(const Key('submit-feedback')));
    await tester.pumpAndSettle(const Duration(seconds: 3));

    expect(find.textContaining('Thanks,'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byKey(const Key('submit-another')));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('Who is reporting?'), findsOneWidget);
  });
}
