import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/fade_slide.dart';
import 'feedback_form_bloc.dart';

/// Step 2: what went wrong.
class IssueStep extends StatefulWidget {
  const IssueStep({super.key, required this.draft});

  final FeedbackDraft draft;

  static const List<String> issueTypes = <String>[
    'Bug',
    'Crash',
    'UI / UX',
    'Performance',
    'Other',
  ];

  @override
  State<IssueStep> createState() => _IssueStepState();
}

class _IssueStepState extends State<IssueStep> {
  late String _type = IssueStep.issueTypes.contains(widget.draft.issueType)
      ? widget.draft.issueType
      : IssueStep.issueTypes.first;
  late final TextEditingController _title =
      TextEditingController(text: widget.draft.issueTitle);
  late final TextEditingController _description =
      TextEditingController(text: widget.draft.description);

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<FeedbackFormBloc>().add(FeedbackIssueSubmitted(
          issueType: _type,
          issueTitle: _title.text,
          description: _description.text,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: <Widget>[
        FadeSlide(
          child: Text('What went wrong?',
              style: Theme.of(context).textTheme.headlineMedium),
        ),
        const SizedBox(height: 8),
        FadeSlide(
          delay: const Duration(milliseconds: 60),
          child: Text(
            'Pick a category, then describe it the way you would tell a '
            'teammate.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        const SizedBox(height: 26),
        FadeSlide(
          delay: const Duration(milliseconds: 110),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: IssueStep.issueTypes.map((String type) {
              final bool selected = type == _type;
              return GestureDetector(
                onTap: () => setState(() => _type = type),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.accent : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? AppColors.accent : AppColors.border,
                    ),
                    boxShadow: selected
                        ? <BoxShadow>[
                            BoxShadow(
                              color: AppColors.accent.withValues(alpha: 0.25),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    type,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : AppColors.inkSoft,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 24),
        FadeSlide(
          delay: const Duration(milliseconds: 170),
          child: AppTextField(
            key: const Key('field-title'),
            label: 'Title',
            hint: 'Export button freezes on the media screen',
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
          ),
        ),
        const SizedBox(height: 18),
        FadeSlide(
          delay: const Duration(milliseconds: 220),
          child: AppTextField(
            key: const Key('field-description'),
            label: 'Description',
            hint: 'What you did, what you expected, what happened instead.',
            controller: _description,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
          ),
        ),
        const SizedBox(height: 26),
        FadeSlide(
          delay: const Duration(milliseconds: 270),
          child: AppButton(
            key: const Key('continue-issue'),
            label: 'Continue',
            onPressed: _submit,
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () =>
              context.read<FeedbackFormBloc>().add(const FeedbackBackRequested()),
          child: const Text(
            'Back to details',
            style: TextStyle(
              color: AppColors.inkMuted,
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
            ),
          ),
        ),
      ],
    );
  }
}
