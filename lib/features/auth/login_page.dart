import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/config/firebase_config.dart';
import '../../core/preview_mode.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/fade_slide.dart';
import '../../core/widgets/google_glyph.dart';
import 'auth_bloc.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: <Widget>[
          const _AuroraBackdrop(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 12, 26, 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Spacer(flex: 2),
                  const FadeSlide(child: _BrandMark()),
                  const SizedBox(height: 30),
                  FadeSlide(
                    delay: const Duration(milliseconds: 80),
                    child: Text(
                      'RemoteWard',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FadeSlide(
                    delay: const Duration(milliseconds: 140),
                    child: Text(
                      'Feedback, collected properly.\nOne place for every bug, '
                      'screenshot and report from this device.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                  const Spacer(flex: 3),
                  FadeSlide(
                    delay: const Duration(milliseconds: 220),
                    child: const _SignInBlock(),
                  ),
                  const SizedBox(height: 22),
                  FadeSlide(
                    delay: const Duration(milliseconds: 300),
                    child: Row(
                      children: <Widget>[
                        const Icon(Icons.lock_outline,
                            size: 15, color: AppColors.inkMuted),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Only the Google account that claims this device '
                            'can collect feedback.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontSize: 12.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SignInBlock extends StatelessWidget {
  const _SignInBlock();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (AuthState previous, AuthState current) =>
          previous.message != current.message,
      listener: (BuildContext context, AuthState state) {
        final String? message = state.message;
        if (message == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
      builder: (BuildContext context, AuthState state) {
        final bool busy = state.status == AuthStatus.signingIn;
        final bool ready = state.firebaseReady;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _GoogleButton(
              busy: busy,
              enabled: ready || kPreviewMode,
              onPressed: () =>
                  context.read<AuthBloc>().add(const AuthSignInRequested()),
            ),
            if (!ready) ...<Widget>[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Icon(Icons.info_outline,
                        size: 17, color: AppColors.accentDeep),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        kPreviewMode
                            ? 'Firebase is not configured in this build, so '
                                'Google sign-in is switched off. Preview mode '
                                'lets you walk the flow.'
                            : 'Firebase is not configured in this build. Add the '
                                'project values in lib/core/config/'
                                'firebase_config.dart to enable Google sign-in.',
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          color: AppColors.accentDeep,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (kPreviewMode && !FirebaseConfig.isConfigured) ...<Widget>[
              const SizedBox(height: 12),
              TextButton(
                onPressed: busy
                    ? null
                    : () => context
                        .read<AuthBloc>()
                        .add(const AuthSignInRequested()),
                child: const Text(
                  'Continue in preview mode',
                  style: TextStyle(
                    color: AppColors.inkSoft,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _GoogleButton extends StatefulWidget {
  const _GoogleButton({
    required this.onPressed,
    required this.busy,
    required this.enabled,
  });

  final VoidCallback onPressed;
  final bool busy;
  final bool enabled;

  @override
  State<_GoogleButton> createState() => _GoogleButtonState();
}

class _GoogleButtonState extends State<_GoogleButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final bool active = widget.enabled && !widget.busy;
    return GestureDetector(
      onTapDown: active ? (_) => setState(() => _down = true) : null,
      onTapCancel: active ? () => setState(() => _down = false) : null,
      onTapUp: active
          ? (_) {
              setState(() => _down = false);
              widget.onPressed();
            }
          : null,
      child: AnimatedScale(
        scale: _down ? 0.978 : 1,
        duration: const Duration(milliseconds: 140),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 56,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active ? AppColors.border : AppColors.border,
              width: 1.2,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.ink.withValues(alpha: active ? 0.07 : 0.03),
                blurRadius: 26,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Center(
            child: widget.busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const GoogleGlyph(size: 20),
                      const SizedBox(width: 12),
                      Text(
                        'Continue with Google',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.1,
                          color: active ? AppColors.ink : AppColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 62,
      height: 62,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.accent, AppColors.violet],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.35),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: const Icon(Icons.shield_moon_outlined, color: Colors.white, size: 28),
    );
  }
}

/// Two soft radial washes that give the white screen depth without an image.
class _AuroraBackdrop extends StatelessWidget {
  const _AuroraBackdrop();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -140,
            right: -110,
            child: Container(
              width: 360,
              height: 360,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[
                    AppColors.violet.withValues(alpha: 0.18),
                    AppColors.violet.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -160,
            left: -120,
            child: Container(
              width: 380,
              height: 380,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[
                    AppColors.accent.withValues(alpha: 0.14),
                    AppColors.accent.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
