import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/di/injection.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/fade_slide.dart';
import '../../core/widgets/surface_card.dart';
import '../../data/models/feedback_entry.dart';
import '../../data/repositories/feedback_repository.dart';
import 'entries_cubit.dart';

/// Everything collected on this device, plus the gated CSV export.
class EntriesPage extends StatelessWidget {
  const EntriesPage({super.key});

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const EntriesPage());

  @override
  Widget build(BuildContext context) {
    return BlocProvider<EntriesCubit>(
      create: (BuildContext context) => getIt<EntriesCubit>()..load(),
      child: const _EntriesView(),
    );
  }
}

class _EntriesView extends StatelessWidget {
  const _EntriesView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(title: const Text('Saved feedback')),
      body: BlocConsumer<EntriesCubit, EntriesState>(
        listenWhen: (EntriesState previous, EntriesState current) =>
            previous.message != current.message,
        listener: (BuildContext context, EntriesState state) {
          final String? message = state.message;
          if (message == null) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        },
        builder: (BuildContext context, EntriesState state) {
          if (state.loading && state.entries.isEmpty) {
            return const Center(child: CircularProgressIndicator(strokeWidth: 2.4));
          }
          return Column(
            children: <Widget>[
              Expanded(
                child: state.entries.isEmpty
                    ? const _EmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                        itemCount: state.entries.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (BuildContext context, int index) {
                          return FadeSlide(
                            delay: Duration(milliseconds: 40 * (index.clamp(0, 6))),
                            child: _EntryCard(entry: state.entries[index]),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
                child: Column(
                  children: <Widget>[
                    if (state.lastExport != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ExportNote(result: state.lastExport!),
                      ),
                    AppButton(
                      key: const Key('export-csv'),
                      label: 'Export CSV',
                      busy: state.exporting,
                      icon: const Icon(Icons.fingerprint,
                          size: 19, color: Colors.white),
                      onPressed: state.entries.isEmpty
                          ? null
                          : () => context.read<EntriesCubit>().exportCsv(),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Fingerprint or screen lock is required before the file '
                      'leaves the app. Saved to Downloads/RemoteWard Feedback.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry});

  final FeedbackEntry entry;

  @override
  Widget build(BuildContext context) {
    final String when = DateFormat('d MMM · h:mm a').format(entry.createdAt);
    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  entry.issueType,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentDeep,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              const Spacer(),
              Text(when, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            entry.issueTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            entry.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              const Icon(Icons.person_outline, size: 14, color: AppColors.inkMuted),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  entry.submitterName,
                  style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
                ),
              ),
              if (entry.media.isNotEmpty) ...<Widget>[
                const Icon(Icons.attach_file, size: 14, color: AppColors.inkMuted),
                const SizedBox(width: 3),
                Text(
                  '${entry.media.length}',
                  style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
                ),
                const SizedBox(width: 10),
              ],
              if (entry.exportedAt != null)
                const Icon(Icons.check_circle_outline,
                    size: 14, color: AppColors.success),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExportNote extends StatelessWidget {
  const _ExportNote({required this.result});

  final CsvExportResult result;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.successSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.download_done_rounded,
              size: 17, color: AppColors.success),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Last export: ${result.location}',
              style: const TextStyle(
                fontSize: 12,
                height: 1.4,
                color: AppColors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.inbox_outlined, size: 30, color: AppColors.inkMuted),
            const SizedBox(height: 14),
            Text('No feedback yet', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              'Reports you submit from the form land here.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
