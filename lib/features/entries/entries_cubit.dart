import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/services/biometric_service.dart';
import '../../data/models/feedback_entry.dart';
import '../../data/repositories/feedback_repository.dart';

class EntriesState extends Equatable {
  const EntriesState({
    this.loading = true,
    this.exporting = false,
    this.entries = const <FeedbackEntry>[],
    this.lastExport,
    this.message,
  });

  final bool loading;
  final bool exporting;
  final List<FeedbackEntry> entries;
  final CsvExportResult? lastExport;
  final String? message;

  EntriesState copyWith({
    bool? loading,
    bool? exporting,
    List<FeedbackEntry>? entries,
    CsvExportResult? lastExport,
    String? message,
    bool clearMessage = false,
  }) =>
      EntriesState(
        loading: loading ?? this.loading,
        exporting: exporting ?? this.exporting,
        entries: entries ?? this.entries,
        lastExport: lastExport ?? this.lastExport,
        message: clearMessage ? null : (message ?? this.message),
      );

  @override
  List<Object?> get props => <Object?>[loading, exporting, entries, lastExport, message];
}

/// Lists what is stored and runs the gated export.
class EntriesCubit extends Cubit<EntriesState> {
  EntriesCubit(this._repository, this._biometrics) : super(const EntriesState());

  final FeedbackRepository _repository;
  final BiometricService _biometrics;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearMessage: true));
    final List<FeedbackEntry> entries = await _repository.entries();
    emit(state.copyWith(loading: false, entries: entries));
  }

  /// Fingerprint or device credential first, then the CSV.
  Future<void> exportCsv() async {
    if (state.exporting) return;
    emit(state.copyWith(exporting: true, clearMessage: true));
    final BiometricResult auth = await _biometrics.authenticate();
    if (!auth.passed) {
      emit(state.copyWith(
        exporting: false,
        message: auth.message ?? 'Export cancelled.',
      ));
      return;
    }
    try {
      final CsvExportResult result = await _repository.exportCsv();
      await load();
      emit(state.copyWith(
        exporting: false,
        lastExport: result,
        message: 'Exported ${result.rowCount} row'
            '${result.rowCount == 1 ? '' : 's'} to Downloads.',
      ));
    } catch (error) {
      emit(state.copyWith(exporting: false, message: error.toString()));
    }
  }
}
