import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/fade_slide.dart';
import '../../data/models/media_item.dart';
import 'feedback_form_bloc.dart';
import 'media_picker.dart';

/// Step 3: evidence, then submit.
class MediaStep extends StatefulWidget {
  const MediaStep({super.key, required this.draft, required this.submitting});

  final FeedbackDraft draft;
  final bool submitting;

  @override
  State<MediaStep> createState() => _MediaStepState();
}

class _MediaStepState extends State<MediaStep> {
  final MediaPicker _picker = MediaPicker();
  bool _picking = false;

  Future<void> _pick(Future<List<MediaItem>> Function() action) async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final List<MediaItem> items = await action();
      if (items.isNotEmpty && mounted) {
        context.read<FeedbackFormBloc>().add(FeedbackMediaAttached(items));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not attach: $error')));
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<MediaItem> media = widget.draft.media;
    final int totalBytes = widget.draft.mediaBytes;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: <Widget>[
        FadeSlide(
          child: Text('Add evidence',
              style: Theme.of(context).textTheme.headlineMedium),
        ),
        const SizedBox(height: 8),
        FadeSlide(
          delay: const Duration(milliseconds: 60),
          child: Text(
            'Screenshots and a short screen recording make a report easy to act '
            'on. Media is optional.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        const SizedBox(height: 24),
        FadeSlide(
          delay: const Duration(milliseconds: 110),
          child: Row(
            children: <Widget>[
              Expanded(
                child: _AttachTile(
                  icon: Icons.image_outlined,
                  label: 'Screenshots',
                  onTap: _picking ? null : () => _pick(_picker.pickImages),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _AttachTile(
                  icon: Icons.videocam_outlined,
                  label: 'Video',
                  onTap: _picking ? null : () => _pick(_picker.pickVideo),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _AttachTile(
                  icon: Icons.photo_camera_outlined,
                  label: 'Camera',
                  onTap: _picking ? null : () => _pick(_picker.pickFromCamera),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        if (media.isEmpty)
          FadeSlide(
            delay: const Duration(milliseconds: 160),
            child: Container(
              height: 132,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
                color: Colors.white,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.attachment_outlined,
                        color: AppColors.inkMuted, size: 22),
                    const SizedBox(height: 8),
                    Text('Nothing attached yet',
                        style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          )
        else
          FadeSlide(
            delay: const Duration(milliseconds: 160),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: media.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.92,
                  ),
                  itemBuilder: (BuildContext context, int index) {
                    final MediaItem item = media[index];
                    return _MediaTile(
                      item: item,
                      onRemove: () => context
                          .read<FeedbackFormBloc>()
                          .add(FeedbackMediaRemoved(item.path)),
                    );
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  '${media.length} file${media.length == 1 ? '' : 's'} · '
                  '${(totalBytes / (1024 * 1024)).toStringAsFixed(totalBytes > 1048576 ? 1 : 2)} MB',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        const SizedBox(height: 26),
        FadeSlide(
          delay: const Duration(milliseconds: 220),
          child: AppButton(
            key: const Key('submit-feedback'),
            label: 'Submit feedback',
            busy: widget.submitting,
            onPressed: () =>
                context.read<FeedbackFormBloc>().add(const FeedbackSubmitted()),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: widget.submitting
              ? null
              : () => context
                  .read<FeedbackFormBloc>()
                  .add(const FeedbackBackRequested()),
          child: const Text(
            'Back to the issue',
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

class _AttachTile extends StatelessWidget {
  const _AttachTile({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: enabled ? 1 : 0.5,
        child: Container(
          height: 84,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 22, color: AppColors.accent),
              const SizedBox(height: 7),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({required this.item, required this.onRemove});

  final MediaItem item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: item.isVideo
                ? Container(
                    color: AppColors.ink,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Icon(Icons.play_circle_fill_rounded,
                            color: Colors.white, size: 26),
                        const SizedBox(height: 6),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            item.sizeLabel,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 10.5),
                          ),
                        ),
                      ],
                    ),
                  )
                : Image.file(
                    File(item.path),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.accentSoft,
                      child: const Icon(Icons.broken_image_outlined,
                          color: AppColors.accentDeep),
                    ),
                  ),
          ),
        ),
        Positioned(
          top: 5,
          right: 5,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close_rounded, size: 13, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
