import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/fade_slide.dart';
import 'feedback_form_bloc.dart';

/// Step 1: who is reporting.
class DetailsStep extends StatefulWidget {
  const DetailsStep({super.key, required this.draft});

  final FeedbackDraft draft;

  @override
  State<DetailsStep> createState() => _DetailsStepState();
}

class _DetailsStepState extends State<DetailsStep> {
  late final TextEditingController _name =
      TextEditingController(text: widget.draft.name);
  late final TextEditingController _email =
      TextEditingController(text: widget.draft.email);
  late final TextEditingController _contact =
      TextEditingController(text: widget.draft.contact);

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _contact.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<FeedbackFormBloc>().add(FeedbackDetailsSubmitted(
          name: _name.text,
          email: _email.text,
          contact: _contact.text,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: <Widget>[
        FadeSlide(
          child: Text('Who is reporting?',
              style: Theme.of(context).textTheme.headlineMedium),
        ),
        const SizedBox(height: 8),
        FadeSlide(
          delay: const Duration(milliseconds: 60),
          child: Text(
            'We pass these details along with the report so the team can '
            'follow up.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        const SizedBox(height: 28),
        FadeSlide(
          delay: const Duration(milliseconds: 120),
          child: AppTextField(
            key: const Key('field-name'),
            label: 'Full name',
            hint: 'Abhijeet Ambi',
            controller: _name,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.name],
          ),
        ),
        const SizedBox(height: 18),
        FadeSlide(
          delay: const Duration(milliseconds: 170),
          child: AppTextField(
            key: const Key('field-email'),
            label: 'Email',
            hint: 'you@example.com',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.email],
          ),
        ),
        const SizedBox(height: 18),
        FadeSlide(
          delay: const Duration(milliseconds: 220),
          child: AppTextField(
            key: const Key('field-contact'),
            label: 'Contact number',
            hint: '+91 98765 43210',
            controller: _contact,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            autofillHints: const <String>[AutofillHints.telephoneNumber],
          ),
        ),
        const SizedBox(height: 28),
        FadeSlide(
          delay: const Duration(milliseconds: 280),
          child: AppButton(
            key: const Key('continue-details'),
            label: 'Continue',
            onPressed: _submit,
          ),
        ),
        const SizedBox(height: 14),
        const _Hint(
          icon: Icons.arrow_forward_rounded,
          text: 'Next: the issue itself',
        ),
      ],
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(icon, size: 13, color: AppColors.inkMuted),
        const SizedBox(width: 6),
        Text(text, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
