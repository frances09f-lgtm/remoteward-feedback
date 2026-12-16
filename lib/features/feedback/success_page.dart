import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/fade_slide.dart';
import '../../core/widgets/surface_card.dart';
import '../../data/models/feedback_entry.dart';
import 'feedback_form_bloc.dart';

/// Confirmation, then straight back to a blank form for the next report.
class SuccessPage extends StatelessWidget {
  const SuccessPage({
    super.key,
    required this.entry,
    required this.firstName,
    this.onViewEntries,
  });

  final FeedbackEntry entry;
  final String firstName;
  final VoidCallback? onViewEntries;

  @override
  Widget build(BuildContext context) {
    final String when =
        DateFormat('d MMM, h:mm a').format(entry.createdAt);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Spacer(),
              const Center(child: _AnimatedTick()),
              const SizedBox(height: 34),
              FadeSlide(
                delay: const Duration(milliseconds: 120),
                child: Center(
                  child: Text(
                    'Thanks, $firstName',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              FadeSlide(
                delay: const Duration(milliseconds: 180),
                child: Center(
                  child: Text(
                    'Your report is saved on this device and ready to export.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              FadeSlide(
                delay: const Duration(milliseconds: 240),
                child: SurfaceCard(
                  child: Column(
                    children: <Widget>[
                      _Row(label: 'Issue', value: entry.issueLabel),
                      const SizedBox(height: 12),
                      _Row(label: 'Reported by', value: entry.submitterName),
                      const SizedBox(height: 12),
                      _Row(label: 'Logged', value: when),
                      const SizedBox(height: 12),
                      _Row(
                        label: 'Media',
                        value: entry.media.isEmpty
                            ? 'None'
                            : '${entry.media.length} file'
                                '${entry.media.length == 1 ? '' : 's'} in Downloads',
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              FadeSlide(
                delay: const Duration(milliseconds: 300),
                child: AppButton(
                  key: const Key('submit-another'),
                  label: 'Submit another',
                  onPressed: () {
                    context.read<FeedbackFormBloc>().add(const FeedbackReset());
                    Navigator.of(context).pop();
                  },
                ),
              ),
              const SizedBox(height: 10),
              if (onViewEntries != null)
                TextButton(
                  onPressed: onViewEntries,
                  child: const Text(
                    'View saved entries',
                    style: TextStyle(
                      color: AppColors.inkMuted,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 92,
          child: Text(label, style: Theme.of(context).textTheme.labelSmall),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}

/// A tick that draws itself, so the confirmation lands with a little motion.
class _AnimatedTick extends StatefulWidget {
  const _AnimatedTick();

  @override
  State<_AnimatedTick> createState() => _AnimatedTickState();
}

class _AnimatedTickState extends State<_AnimatedTick>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 780),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        return Container(
          width: 104,
          height: 104,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.successSoft,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.success.withValues(alpha: 0.18),
                blurRadius: 30,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Center(
            child: SizedBox(
              width: 52,
              height: 52,
              child: CustomPaint(
                painter: _TickPainter(
                  progress: Curves.easeOutCubic.transform(_controller.value),
                  color: AppColors.success,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TickPainter extends CustomPainter {
  _TickPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Path path = Path()
      ..moveTo(size.width * 0.16, size.height * 0.54)
      ..lineTo(size.width * 0.42, size.height * 0.78)
      ..lineTo(size.width * 0.86, size.height * 0.24);
    final PathMetric? metric = path.computeMetrics().isEmpty
        ? null
        : path.computeMetrics().first;
    if (metric == null) return;
    final Path partial = metric.extractPath(
      0,
      metric.length * progress.clamp(0.0, 1.0),
    );
    canvas.drawPath(partial, paint);
  }

  @override
  bool shouldRepaint(covariant _TickPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
