import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_bloc.dart';
import 'features/auth/login_page.dart';
import 'features/feedback/feedback_form_bloc.dart';
import 'features/feedback/feedback_flow_page.dart';

class RemoteWardApp extends StatelessWidget {
  const RemoteWardApp({super.key, required this.firebaseReady});

  final bool firebaseReady;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<AuthBloc>(
          create: (BuildContext context) =>
              getIt<AuthBloc>()..add(const AuthSessionChecked()),
        ),
        BlocProvider<FeedbackFormBloc>(
          create: (BuildContext context) => getIt<FeedbackFormBloc>(),
        ),
      ],
      child: MaterialApp(
        title: 'RemoteWard Feedback',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (BuildContext context, AuthState state) {
        switch (state.status) {
          case AuthStatus.unknown:
            return const _Splash();
          case AuthStatus.signedIn:
            return const FeedbackFlowPage();
          case AuthStatus.signedOut:
          case AuthStatus.signingIn:
            return const LoginPage();
        }
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SizedBox(
          width: 26,
          height: 26,
          child: CircularProgressIndicator(strokeWidth: 2.4),
        ),
      ),
    );
  }
}
