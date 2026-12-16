import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remoteward_feedback/core/services/device_info_service.dart';
import 'package:remoteward_feedback/core/services/media_store_service.dart';
import 'package:remoteward_feedback/core/theme/app_theme.dart';
import 'package:remoteward_feedback/data/local/app_database.dart';
import 'package:remoteward_feedback/data/local/feedback_dao.dart';
import 'package:remoteward_feedback/data/models/feedback_entry.dart';
import 'package:remoteward_feedback/data/models/media_item.dart';
import 'package:remoteward_feedback/data/repositories/feedback_repository.dart';
import 'package:remoteward_feedback/features/auth/auth_bloc.dart';
import 'package:remoteward_feedback/features/auth/auth_repository.dart';
import 'package:remoteward_feedback/features/auth/login_page.dart';
import 'package:remoteward_feedback/features/feedback/feedback_flow_page.dart';
import 'package:remoteward_feedback/features/feedback/feedback_form_bloc.dart';
import 'package:remoteward_feedback/features/feedback/success_page.dart';

/// Where the Flutter SDK keeps Roboto and the icon font. Only used by this
/// tool; the file is not picked up by `flutter test` on CI.
const String _fonts = '/tmp/sdk/flutter/bin/cache/artifacts/material_fonts';

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> files) async {
    final FontLoader loader = FontLoader(family);
    for (final String file in files) {
      final Uint8List bytes = File('$_fonts/$file').readAsBytesSync();
      loader.addFont(Future<ByteData>.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  await load('Roboto', <String>[
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
    'Roboto-Light.ttf',
  ]);
  await load('MaterialIcons', <String>['MaterialIcons-Regular.otf']);
}

FeedbackFormBloc _formBloc() {
  final AuthRepository auth = AuthRepository(firebaseReady: false);
  final FeedbackRepository repository = FeedbackRepository(
    dao: FeedbackDao(AppDatabase()),
    mediaStore: MediaStoreService(),
    deviceInfo: DeviceInfoService(),
  );
  return FeedbackFormBloc(repository: repository, authRepository: auth);
}

Widget _app(Widget home, {FeedbackFormBloc? formBloc, AuthBloc? authBloc}) {
  final List<BlocProvider<dynamic>> providers = <BlocProvider<dynamic>>[
    BlocProvider<AuthBloc>(
      create: (_) => authBloc ?? AuthBloc(AuthRepository(firebaseReady: true)),
    ),
    BlocProvider<FeedbackFormBloc>(
      create: (_) => formBloc ?? _formBloc(),
    ),
  ];
  return MultiBlocProvider(
    providers: providers,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: home,
    ),
  );
}

/// Run with:
///   flutter test --update-goldens tool/golden_shots/goldens_test.dart
void main() {
  setUpAll(_loadFonts);

  testWidgets('login screen', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const LoginPage()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 700));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/01-login.png'),
    );
  });

  testWidgets('details step', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const FeedbackFlowPage()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.enterText(find.byKey(const Key('field-name')), 'Abhijeet Ambi');
    await tester.enterText(
        find.byKey(const Key('field-email')), 'abhijeet@example.com');
    await tester.enterText(
        find.byKey(const Key('field-contact')), '+91 98765 43210');
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/02-details.png'),
    );
  });

  testWidgets('issue step', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final FeedbackFormBloc bloc = _formBloc();
    bloc.add(const FeedbackDetailsSubmitted(
      name: 'Abhijeet Ambi',
      email: 'abhijeet@example.com',
      contact: '+91 98765 43210',
    ));
    await tester.pumpWidget(_app(const FeedbackFlowPage(), formBloc: bloc));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.enterText(find.byKey(const Key('field-title')),
        'Export button is hard to find');
    await tester.enterText(find.byKey(const Key('field-description')),
        'The CSV export sits at the bottom of the saved list with no shortcut '
        'from the form, so it takes four taps to reach.');
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/03-issue.png'),
    );
  });

  testWidgets('media step', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final FeedbackFormBloc bloc = _formBloc();
    bloc.add(const FeedbackDetailsSubmitted(
      name: 'Abhijeet Ambi',
      email: 'abhijeet@example.com',
      contact: '+91 98765 43210',
    ));
    bloc.add(const FeedbackIssueSubmitted(
      issueType: 'UI / UX',
      issueTitle: 'Export button is hard to find',
      description: 'The CSV export sits at the bottom of the saved list with '
          'no shortcut from the form, so it takes four taps to reach.',
    ));
    await tester.pumpWidget(_app(const FeedbackFlowPage(), formBloc: bloc));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 700));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/04-media.png'),
    );
  });

  testWidgets('thank you', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final FeedbackEntry entry = FeedbackEntry(
      id: 1,
      createdAt: DateTime(2026, 12, 16, 20, 42),
      ownerEmail: 'abhijeet@example.com',
      ownerUid: 'uid',
      submitterName: 'Abhijeet Ambi',
      submitterEmail: 'abhijeet@example.com',
      submitterContact: '+91 98765 43210',
      issueType: 'UI / UX',
      issueTitle: 'Export button is hard to find',
      description: 'The CSV export sits at the bottom of the saved list.',
      deviceSummary: 'OnePlus 11, Android 15 (API 35)',
      media: const <MediaItem>[
        MediaItem(
          path: 'Downloads/RemoteWard Feedback/shot.png',
          fileName: 'shot.png',
          mimeType: 'image/png',
          bytes: 1024,
        ),
      ],
    );
    await tester.pumpWidget(
      _app(SuccessPage(entry: entry, firstName: 'Abhijeet')),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 700));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/05-thankyou.png'),
    );
  });
}
