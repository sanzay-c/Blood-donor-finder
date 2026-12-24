import 'dart:async';

import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/app_user.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/get_current_user.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/get_my_profile.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/sign_out.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Base state for [SessionCubit].
sealed class SessionState extends Equatable {
  const SessionState();

  @override
  List<Object?> get props => const [];
}

/// Session/profile state is being loaded.
final class SessionLoading extends SessionState {
  const SessionLoading();
}

/// No authenticated user is present.
final class SessionUnauthenticated extends SessionState {
  const SessionUnauthenticated();
}

/// A user is authenticated and their profile has been loaded.
final class SessionAuthenticated extends SessionState {
  const SessionAuthenticated({required this.user, required this.profile});

  final AppUser user;
  final Profile profile;

  bool get isProfileComplete => profile.isComplete;

  @override
  List<Object?> get props => [user, profile];
}

/// Session or profile could not be loaded.
final class SessionFailure extends SessionState {
  const SessionFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

/// App-wide auth session state that drives router redirects.
@injectable
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(
    this._watchAuthState,
    this._getCurrentUser,
    this._getMyProfile,
    this._signOut,
  ) : super(const SessionLoading());

  final WatchAuthState _watchAuthState;
  final GetCurrentUser _getCurrentUser;
  final GetMyProfile _getMyProfile;
  final SignOut _signOut;

  StreamSubscription<AppUser?>? _subscription;
  int _loadSequence = 0;
  AppUser? _pendingUser;
  bool _started = false;

  /// Starts listening to auth changes and loads the initial session once.
  void start() {
    if (_started) {
      return;
    }
    _started = true;
    _subscription = _watchAuthState(const NoParams()).listen(
      (user) {
        if (isClosed) {
          return;
        }
        if (user == null) {
          _setUnauthenticated();
          return;
        }
        _loadProfile(user);
      },
      onError: (Object _, StackTrace _) {
        if (!isClosed && state is SessionLoading) {
          emit(const SessionFailure(UnknownFailure()));
        }
      },
    );
  }

  /// Called after OTP verification so the new session is resolved immediately.
  Future<void> handleSignedIn(AppUser user) => _loadProfile(user);

  /// Re-reads the persisted session and reloads the profile from the backend.
  Future<void> refresh() async {
    final result = await _getCurrentUser(const NoParams());
    if (isClosed) {
      return;
    }
    result.fold((failure) => emit(SessionFailure(failure)), (user) {
      if (user == null) {
        _setUnauthenticated();
      } else {
        _loadProfile(user, force: true);
      }
    });
  }

  /// Updates the in-memory profile after a successful save.
  Future<void> applyProfile(Profile profile) async {
    final current = state;
    if (current is SessionAuthenticated) {
      emit(SessionAuthenticated(user: current.user, profile: profile));
      return;
    }
    await refresh();
  }

  /// Signs out locally and returns a failure when the call did not succeed.
  /// Clears the in-memory session without making a network call.
  void clearLocalSession() {
    if (!isClosed) {
      _setUnauthenticated();
    }
  }

  Future<Failure?> signOut() async {
    final result = await _signOut(const NoParams());
    if (isClosed) {
      return null;
    }
    return result.fold((failure) => failure, (_) {
      _setUnauthenticated();
      return null;
    });
  }

  void _setUnauthenticated() {
    _loadSequence++;
    _pendingUser = null;
    emit(const SessionUnauthenticated());
  }

  Future<void> _loadProfile(AppUser user, {bool force = false}) async {
    final current = state;
    if (!force &&
        current is SessionAuthenticated &&
        current.user.id == user.id) {
      return;
    }
    if (current is SessionLoading && _pendingUser?.id == user.id) {
      return;
    }

    final sequence = ++_loadSequence;
    _pendingUser = user;
    if (state is! SessionLoading) {
      emit(const SessionLoading());
    }

    final result = await _getMyProfile(const NoParams());
    if (isClosed || sequence != _loadSequence) {
      return;
    }
    _pendingUser = null;
    result.fold(
      (failure) => emit(SessionFailure(failure)),
      (profile) => emit(SessionAuthenticated(user: user, profile: profile)),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
