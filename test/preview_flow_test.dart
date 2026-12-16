import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remoteward_feedback/app.dart';
import 'package:remoteward_feedback/core/di/injection.dart';
import 'package:remoteward_feedback/core/preview_mode.dart';

/// Guards the preview path: without Firebase the login screen must offer the
/// preview route and it must land on the reporter-details step.
///
/// Run it with:
///   flutter test --dart-define=PREVIEW_MODE=true test/preview_flow_test.dart
void main() {
  testWidgets('preview mode opens the form', (WidgetTester tester) async {
    if (!kPreviewMode) {
      return;
    }
    await configureDependencies(firebaseReady: false);
    await tester.pumpWidget(const RemoteWardApp(firebaseReady: false));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue in preview mode'), findsOneWidget);

    await tester.tap(find.text('Continue in preview mode'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Who is reporting?'), findsOneWidget);
  });
}
