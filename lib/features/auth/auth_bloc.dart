import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/preview_mode.dart';
import 'auth_repository.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

class AuthSessionChecked extends AuthEvent {
  const AuthSessionChecked();
}

class AuthSignInRequested extends AuthEvent {
  const AuthSignInRequested();
}

class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

enum AuthStatus { unknown, signedOut, signingIn, signedIn }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.message,
    this.firebaseReady = true,
  });

  final AuthStatus status;
  final AuthUser? user;
  final String? message;
  final bool firebaseReady;

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    String? message,
    bool? firebaseReady,
    bool clearMessage = false,
    bool clearUser = false,
  }) =>
      AuthState(
        status: status ?? this.status,
        user: clearUser ? null : (user ?? this.user),
        message: clearMessage ? null : (message ?? this.message),
        firebaseReady: firebaseReady ?? this.firebaseReady,
      );

  @override
  List<Object?> get props => <Object?>[status, user?.uid, message, firebaseReady];
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository)
      : super(AuthState(
          status: AuthStatus.unknown,
          firebaseReady: _repository.isConfigured,
        )) {
    on<AuthSessionChecked>(_onSessionChecked);
    on<AuthSignInRequested>(_onSignInRequested);
    on<AuthSignOutRequested>(_onSignOutRequested);
  }

  final AuthRepository _repository;

  Future<void> _onSessionChecked(
    AuthSessionChecked event,
    Emitter<AuthState> emit,
  ) async {
    final AuthUser? user = await _repository.currentUser();
    emit(state.copyWith(
      status: user == null ? AuthStatus.signedOut : AuthStatus.signedIn,
      user: user,
      clearUser: user == null,
      clearMessage: true,
    ));
  }

  Future<void> _onSignInRequested(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (!_repository.isConfigured && !kPreviewMode) {
      emit(state.copyWith(
        status: AuthStatus.signedOut,
        message: 'Firebase is not configured for this build.',
      ));
      return;
    }
    emit(state.copyWith(status: AuthStatus.signingIn, clearMessage: true));
    try {
      final AuthUser user = await _repository.signInWithGoogle();
      emit(state.copyWith(status: AuthStatus.signedIn, user: user));
    } on DeviceOwnerMismatch catch (error) {
      emit(state.copyWith(
        status: AuthStatus.signedOut,
        message: error.toString(),
        clearUser: true,
      ));
    } on AuthFailure catch (error) {
      emit(state.copyWith(
        status: AuthStatus.signedOut,
        message: error.message,
        clearUser: true,
      ));
    } catch (error) {
      emit(state.copyWith(
        status: AuthStatus.signedOut,
        message: 'Sign-in failed. Please try again.',
        clearUser: true,
      ));
    }
  }

  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _repository.signOut();
    emit(state.copyWith(status: AuthStatus.signedOut, clearUser: true, clearMessage: true));
  }
}
