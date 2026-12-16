import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/step_progress.dart';
import '../auth/auth_bloc.dart';
import '../entries/entries_page.dart';
import 'details_step.dart';
import 'feedback_form_bloc.dart';
import 'issue_step.dart';
import 'media_step.dart';
import 'success_page.dart';

/// The three-step collector. One page, one BLoC: the step changes animate in
/// place so the flow never feels like separate screens stitched together.
class FeedbackFlowPage extends StatelessWidget {
  const FeedbackFlowPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FeedbackFormBloc, FeedbackFormState>(
      listenWhen: (FeedbackFormState previous, FeedbackFormState current) =>
          current.saved != null && previous.saved?.id != current.saved?.id,
      listener: (BuildContext context, FeedbackFormState state) {
        final entry = state.saved;
        if (entry == null) return;
        final AuthState auth = context.read<AuthBloc>().state;
        Navigator.of(context).push(appRoute<void>(
          SuccessPage(
            entry: entry,
            firstName: auth.user?.firstName ?? 'there',
            onViewEntries: () => Navigator.of(context).push(EntriesPage.route()),
          ),
        ));
      },
      builder: (BuildContext context, FeedbackFormState state) {
        return PopScope(
          canPop: state.step == FeedbackStep.details,
          onPopInvokedWithResult: (bool didPop, Object? result) {
            if (!didPop && state.step != FeedbackStep.details) {
              context.read<FeedbackFormBloc>().add(const FeedbackBackRequested());
            }
          },
          child: Scaffold(
            backgroundColor: AppColors.canvas,
            body: SafeArea(
              child: Column(
                children: <Widget>[
                  const _FlowHeader(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 6, 24, 0),
                    child: StepProgress(
                      currentStep: state.stepIndex,
                      labels: const <String>[
                        'Reporter details',
                        'The issue',
                        'Evidence',
                      ],
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 240),
                    alignment: Alignment.topCenter,
                    child: state.error == null
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                            padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                            child: _ErrorBanner(message: state.error!),
                          ),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 340),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (Widget child, Animation<double> animation) {
                        final Animation<Offset> slide = Tween<Offset>(
                          begin: const Offset(0.06, 0),
                          end: Offset.zero,
                        ).animate(animation);
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(position: slide, child: child),
                        );
                      },
                      child: switch (state.step) {
                        FeedbackStep.details => DetailsStep(
                            key: const ValueKey<String>('details'),
                            draft: state.draft,
                          ),
                        FeedbackStep.issue => IssueStep(
                            key: const ValueKey<String>('issue'),
                            draft: state.draft,
                          ),
                        FeedbackStep.media => MediaStep(
                            key: const ValueKey<String>('media'),
                            draft: state.draft,
                            submitting: state.submitting,
                          ),
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FlowHeader extends StatelessWidget {
  const _FlowHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[AppColors.accent, AppColors.violet],
              ),
            ),
            child: const Icon(Icons.shield_moon_outlined,
                color: Colors.white, size: 17),
          ),
          const SizedBox(width: 10),
          Text('RemoteWard', style: Theme.of(context).textTheme.titleLarge),
          const Spacer(),
          IconButton(
            tooltip: 'Saved feedback',
            onPressed: () =>
                Navigator.of(context).push(EntriesPage.route()),
            icon: const Icon(Icons.inbox_outlined),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () =>
                context.read<AuthBloc>().add(const AuthSignOutRequested()),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.error_outline, size: 17, color: AppColors.danger),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: AppColors.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
