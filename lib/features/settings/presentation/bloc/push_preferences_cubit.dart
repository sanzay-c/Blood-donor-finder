import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/notifications/domain/entities/notification_permission.dart';
import 'package:blood_donor_finder/features/notifications/domain/usecases/notification_permission_usecases.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/notification_preferences.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/get_notification_preferences.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/set_push_preferences.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

enum PushPreferencesStatus { initial, loading, ready, failure }

class PushPreferencesState extends Equatable {
  const PushPreferencesState({
    this.status = PushPreferencesStatus.initial,
    this.preferences = const NotificationPreferences(),
    this.failure,
    this.isSaving = false,
    this.saveFailure,
    this.permissionStatus,
    this.permissionBlocked = false,
  });

  final PushPreferencesStatus status;
  final NotificationPreferences preferences;
  final Failure? failure;
  final bool isSaving;
  final Failure? saveFailure;
  final NotificationPermissionStatus? permissionStatus;
  final bool permissionBlocked;

  PushPreferencesState copyWith({
    PushPreferencesStatus? status,
    NotificationPreferences? preferences,
    Failure? failure,
    bool? isSaving,
    Failure? saveFailure,
    NotificationPermissionStatus? permissionStatus,
    bool? permissionBlocked,
    bool clearFailure = false,
    bool clearSaveFailure = false,
    bool clearPermissionBlocked = false,
  }) {
    return PushPreferencesState(
      status: status ?? this.status,
      preferences: preferences ?? this.preferences,
      failure: clearFailure ? null : failure ?? this.failure,
      isSaving: isSaving ?? this.isSaving,
      saveFailure: clearSaveFailure ? null : saveFailure ?? this.saveFailure,
      permissionStatus: permissionStatus ?? this.permissionStatus,
      permissionBlocked: clearPermissionBlocked
          ? false
          : permissionBlocked ?? this.permissionBlocked,
    );
  }

  @override
  List<Object?> get props => [
    status,
    preferences,
    failure,
    isSaving,
    saveFailure,
    permissionStatus,
    permissionBlocked,
  ];
}

@injectable
class PushPreferencesCubit extends Cubit<PushPreferencesState> {
  PushPreferencesCubit(
    this._getPreferences,
    this._setPreferences,
    this._getPermission,
    this._requestPermission,
    this._openSettings,
  ) : super(const PushPreferencesState());

  final GetNotificationPreferences _getPreferences;
  final SetPushPreferences _setPreferences;
  final GetNotificationPermission _getPermission;
  final RequestNotificationPermission _requestPermission;
  final OpenNotificationSettings _openSettings;

  Future<void> load() async {
    if (state.isSaving) {
      return;
    }
    emit(const PushPreferencesState(status: PushPreferencesStatus.loading));
    final prefsResult = await _getPreferences(const NoParams());
    if (isClosed) {
      return;
    }
    final prefs = _valueOrNull(prefsResult);
    if (prefs == null) {
      emit(
        PushPreferencesState(
          status: PushPreferencesStatus.failure,
          failure: _failureOrNull(prefsResult),
        ),
      );
      return;
    }
    final permissionResult = await _getPermission(const NoParams());
    if (isClosed) {
      return;
    }
    emit(
      PushPreferencesState(
        status: PushPreferencesStatus.ready,
        preferences: prefs,
        permissionStatus: _valueOrNull(permissionResult),
      ),
    );
  }

  Future<void> setPushRequests(bool value) {
    return _update(state.preferences.copyWith(pushRequests: value));
  }

  Future<void> setPushUpdates(bool value) {
    return _update(state.preferences.copyWith(pushUpdates: value));
  }

  Future<void> _update(NotificationPreferences next) async {
    if (state.status != PushPreferencesStatus.ready || state.isSaving) {
      return;
    }
    final previous = state.preferences;
    if (next == previous) {
      return;
    }
    final enabling = next.pushRequests || next.pushUpdates;
    var permission = state.permissionStatus;
    if (enabling && !(permission?.isAllowed ?? false)) {
      final check = await _getPermission(const NoParams());
      if (isClosed) {
        return;
      }
      permission = _valueOrNull(check);
      if (!(permission?.isAllowed ?? false)) {
        final request = await _requestPermission(const NoParams());
        if (isClosed) {
          return;
        }
        permission = _valueOrNull(request);
        if (!(permission?.isAllowed ?? false)) {
          emit(
            state.copyWith(
              permissionStatus: permission,
              permissionBlocked: permission == null || _isBlocked(permission),
            ),
          );
          return;
        }
      }
    }

    emit(
      state.copyWith(
        preferences: next,
        isSaving: true,
        permissionStatus: permission,
        clearSaveFailure: true,
        clearPermissionBlocked: true,
      ),
    );
    final result = await _setPreferences(
      SetPushPreferencesParams(preferences: next),
    );
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          preferences: previous,
          isSaving: false,
          saveFailure: failure,
        ),
      ),
      (saved) => emit(
        state.copyWith(
          preferences: saved,
          isSaving: false,
          clearSaveFailure: true,
        ),
      ),
    );
  }

  Future<void> requestPermission() async {
    if (state.status != PushPreferencesStatus.ready || state.isSaving) {
      return;
    }
    emit(
      state.copyWith(
        isSaving: true,
        clearSaveFailure: true,
        clearPermissionBlocked: true,
      ),
    );
    final result = await _requestPermission(const NoParams());
    if (isClosed) {
      return;
    }
    final status = _valueOrNull(result);
    if (status == null) {
      emit(
        state.copyWith(
          isSaving: false,
          saveFailure: _failureOrNull(result),
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        isSaving: false,
        permissionStatus: status,
        permissionBlocked: _isBlocked(status),
      ),
    );
  }

  Future<void> refreshPermission() async {
    if (state.status != PushPreferencesStatus.ready || state.isSaving) {
      return;
    }
    final result = await _getPermission(const NoParams());
    if (isClosed) {
      return;
    }
    final status = _valueOrNull(result);
    if (status == null) {
      return;
    }
    emit(
      state.copyWith(
        permissionStatus: status,
        permissionBlocked: _isBlocked(status),
      ),
    );
  }

  Future<void> openSettings() async {
    if (state.status != PushPreferencesStatus.ready || state.isSaving) {
      return;
    }
    emit(state.copyWith(clearSaveFailure: true));
    final result = await _openSettings(const NoParams());
    if (isClosed) {
      return;
    }
    final failure = _failureOrNull(result);
    if (failure != null) {
      emit(state.copyWith(saveFailure: failure));
    }
  }

  bool _isBlocked(NotificationPermissionStatus status) {
    return status == NotificationPermissionStatus.permanentlyDenied ||
        status == NotificationPermissionStatus.restricted;
  }

  void clearSaveFailure() {
    if (state.saveFailure != null) {
      emit(state.copyWith(clearSaveFailure: true));
    }
  }

  void clearPermissionBlocked() {
    if (state.permissionBlocked) {
      emit(state.copyWith(clearPermissionBlocked: true));
    }
  }

  T? _valueOrNull<T>(Either<Failure, T> result) {
    return result.fold((_) => null, (value) => value);
  }

  Failure? _failureOrNull<T>(Either<Failure, T> result) {
    return result.fold((failure) => failure, (_) => null);
  }
}
