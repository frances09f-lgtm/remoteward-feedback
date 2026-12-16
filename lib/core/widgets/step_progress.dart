import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Three-segment progress rail with the current step named underneath.
class StepProgress extends StatelessWidget {
  const StepProgress({
    super.key,
    required this.currentStep,
    required this.labels,
  });

  final int currentStep;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: List<Widget>.generate(labels.length, (int index) {
            final bool done = index < currentStep;
            final bool active = index == currentStep;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index == labels.length - 1 ? 0 : 6),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  height: 4,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    color: done || active ? AppColors.accent : AppColors.border,
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          child: Row(
            key: ValueKey<int>(currentStep),
            children: <Widget>[
              Text(
                'STEP ${currentStep + 1} OF ${labels.length}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  labels[currentStep],
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
