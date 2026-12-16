import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/feedback_entry.dart';
import '../../data/models/media_item.dart';
import '../../data/repositories/feedback_repository.dart';
import '../auth/auth_repository.dart';

enum FeedbackStep { details, issue, media }

class FeedbackDraft extends Equatable {
  const FeedbackDraft({
    this.name = '',
    this.email = '',
    this.contact = '',
    this.issueType = 'Bug',
    this.issueTitle = '',
    this.description = '',
    this.media = const <MediaItem>[],
  });

  final String name;
  final String email;
  final String contact;
  final String issueType;
  final String issueTitle;
  final String description;
  final List<MediaItem> media;

  int get mediaBytes =>
      media.fold<int>(0, (int sum, MediaItem item) => sum + item.bytes);

  FeedbackDraft copyWith({
    String? name,
    String? email,
    String? contact,
    String? issueType,
    String? issueTitle,
    String? description,
    List<MediaItem>? media,
  }) =>
      FeedbackDraft(
        name: name ?? this.name,
        email: email ?? this.email,
        contact: contact ?? this.contact,
        issueType: issueType ?? this.issueType,
        issueTitle: issueTitle ?? this.issueTitle,
        description: description ?? this.description,
        media: media ?? this.media,
      );

  @override
  List<Object?> get props =>
      <Object?>[name, email, contact, issueType, issueTitle, description, media];
}

sealed class FeedbackFormEvent extends Equatable {
  const FeedbackFormEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

class FeedbackDetailsSubmitted extends FeedbackFormEvent {
  const FeedbackDetailsSubmitted({
    required this.name,
    required this.email,
    required this.contact,
  });

  final String name;
  final String email;
  final String contact;

  @override
  List<Object?> get props => <Object?>[name, email, contact];
}

class FeedbackIssueSubmitted extends FeedbackFormEvent {
  const FeedbackIssueSubmitted({
    required this.issueType,
    required this.issueTitle,
    required this.description,
  });

  final String issueType;
  final String issueTitle;
  final String description;

  @override
  List<Object?> get props => <Object?>[issueType, issueTitle, description];
}

class FeedbackBackRequested extends FeedbackFormEvent {
  const FeedbackBackRequested();
}

class FeedbackMediaAttached extends FeedbackFormEvent {
  const FeedbackMediaAttached(this.items);

  final List<MediaItem> items;

  @override
  List<Object?> get props => <Object?>[items];
}

class FeedbackMediaRemoved extends FeedbackFormEvent {
  const FeedbackMediaRemoved(this.path);

  final String path;

  @override
  List<Object?> get props => <Object?>[path];
}

class FeedbackSubmitted extends FeedbackFormEvent {
  const FeedbackSubmitted();
}

class FeedbackReset extends FeedbackFormEvent {
  const FeedbackReset();
}

class FeedbackFormState extends Equatable {
  const FeedbackFormState({
    this.step = FeedbackStep.details,
    this.draft = const FeedbackDraft(),
    this.submitting = false,
    this.error,
    this.saved,
  });

  final FeedbackStep step;
  final FeedbackDraft draft;
  final bool submitting;
  final String? error;
  final FeedbackEntry? saved;

  int get stepIndex => step.index;

  FeedbackFormState copyWith({
    FeedbackStep? step,
    FeedbackDraft? draft,
    bool? submitting,
    String? error,
    FeedbackEntry? saved,
    bool clearError = false,
    bool clearSaved = false,
  }) =>
      FeedbackFormState(
        step: step ?? this.step,
        draft: draft ?? this.draft,
        submitting: submitting ?? this.submitting,
        error: clearError ? null : (error ?? this.error),
        saved: clearSaved ? null : (saved ?? this.saved),
      );

  @override
  List<Object?> get props => <Object?>[step, draft, submitting, error, saved];
}

/// Owns the three-step flow, its validation and the submit.
class FeedbackFormBloc extends Bloc<FeedbackFormEvent, FeedbackFormState> {
  FeedbackFormBloc({
    required FeedbackRepository repository,
    required AuthRepository authRepository,
  })  : _repository = repository,
        _authRepository = authRepository,
        super(const FeedbackFormState()) {
    on<FeedbackDetailsSubmitted>(_onDetailsSubmitted);
    on<FeedbackIssueSubmitted>(_onIssueSubmitted);
    on<FeedbackBackRequested>(_onBackRequested);
    on<FeedbackMediaAttached>(_onMediaAttached);
    on<FeedbackMediaRemoved>(_onMediaRemoved);
    on<FeedbackSubmitted>(_onSubmitted);
    on<FeedbackReset>(_onReset);
  }

  final FeedbackRepository _repository;
  final AuthRepository _authRepository;

  static final RegExp _emailPattern =
      RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
  static final RegExp _phonePattern = RegExp(r'^[+0-9 ()-]{7,20}$');

  void _onDetailsSubmitted(
    FeedbackDetailsSubmitted event,
    Emitter<FeedbackFormState> emit,
  ) {
    final String name = event.name.trim();
    final String email = event.email.trim();
    final String contact = event.contact.trim();
    if (name.length < 2) {
      emit(state.copyWith(error: 'Add the name of the person reporting.'));
      return;
    }
    if (!_emailPattern.hasMatch(email)) {
      emit(state.copyWith(error: 'That email address does not look right.'));
      return;
    }
    if (!_phonePattern.hasMatch(contact)) {
      emit(state.copyWith(error: 'Add a contact number we can reach.'));
      return;
    }
    emit(state.copyWith(
      draft: state.draft.copyWith(name: name, email: email, contact: contact),
      step: FeedbackStep.issue,
      clearError: true,
    ));
  }

  void _onIssueSubmitted(
    FeedbackIssueSubmitted event,
    Emitter<FeedbackFormState> emit,
  ) {
    final String title = event.issueTitle.trim();
    final String description = event.description.trim();
    if (title.length < 4) {
      emit(state.copyWith(error: 'Give the issue a short title.'));
      return;
    }
    if (description.length < 10) {
      emit(state.copyWith(error: 'Describe what happened in a sentence or two.'));
      return;
    }
    emit(state.copyWith(
      draft: state.draft.copyWith(
        issueType: event.issueType,
        issueTitle: title,
        description: description,
      ),
      step: FeedbackStep.media,
      clearError: true,
    ));
  }

  void _onBackRequested(
    FeedbackBackRequested event,
    Emitter<FeedbackFormState> emit,
  ) {
    if (state.step == FeedbackStep.details) return;
    emit(state.copyWith(
      step: FeedbackStep.values[state.step.index - 1],
      clearError: true,
    ));
  }

  void _onMediaAttached(
    FeedbackMediaAttached event,
    Emitter<FeedbackFormState> emit,
  ) {
    final List<MediaItem> merged = <MediaItem>[...state.draft.media];
    for (final MediaItem item in event.items) {
      if (!merged.any((MediaItem existing) => existing.path == item.path)) {
        merged.add(item);
      }
    }
    emit(state.copyWith(
      draft: state.draft.copyWith(media: merged),
      clearError: true,
    ));
  }

  void _onMediaRemoved(
    FeedbackMediaRemoved event,
    Emitter<FeedbackFormState> emit,
  ) {
    emit(state.copyWith(
      draft: state.draft.copyWith(
        media: state.draft.media
            .where((MediaItem item) => item.path != event.path)
            .toList(),
      ),
    ));
  }

  Future<void> _onSubmitted(
    FeedbackSubmitted event,
    Emitter<FeedbackFormState> emit,
  ) async {
    if (state.submitting) return;
    emit(state.copyWith(submitting: true, clearError: true));
    try {
      final AuthUser? user = await _authRepository.currentUser();
      final String ownerEmail = user?.email ?? 'device-owner@local';
      final String ownerUid = user?.uid ?? 'device-owner';
      final String device = await _repository.deviceSummary();
      final FeedbackDraft draft = state.draft;
      final FeedbackEntry entry = FeedbackEntry(
        createdAt: DateTime.now(),
        ownerEmail: ownerEmail,
        ownerUid: ownerUid,
        submitterName: draft.name,
        submitterEmail: draft.email,
        submitterContact: draft.contact,
        issueType: draft.issueType,
        issueTitle: draft.issueTitle,
        description: draft.description,
        deviceSummary: device,
        media: draft.media,
      );
      final FeedbackEntry saved = await _repository.submit(entry);
      emit(state.copyWith(submitting: false, saved: saved));
    } catch (error) {
      emit(state.copyWith(
        submitting: false,
        error: 'Could not save the feedback. ${_describe(error)}',
      ));
    }
  }

  void _onReset(FeedbackReset event, Emitter<FeedbackFormState> emit) {
    emit(const FeedbackFormState());
  }

  String _describe(Object error) {
    final String text = error.toString();
    return text.length > 120 ? '${text.substring(0, 117)}...' : text;
  }
}
