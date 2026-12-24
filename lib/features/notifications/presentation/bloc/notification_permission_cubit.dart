import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/notifications/domain/entities/notification_permission.dart';
import 'package:blood_donor_finder/features/notifications/domain/usecases/notification_permission_usecases.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

class NotificationPermissionState extends Equatable {
  const NotificationPermissionState({
    this.status,
    this.isLoading = false,
    this.isRequesting = false,
    this.failure,
  });

  final NotificationPermissionStatus? status;
  final bool isLoading;
  final bool isRequesting;
  final Failure? failure;

  bool get isAllowed => status?.isAllowed ?? false;

  NotificationPermissionState copyWith({
    NotificationPermissionStatus? status,
    bool? isLoading,
    bool? isRequesting,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return NotificationPermissionState(
      status: status ?? this.status,
      isLoading: isLoading ?? this.isLoading,
      isRequesting: isRequesting ?? this.isRequesting,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [status, isLoading, isRequesting, failure];
}

@injectable
class NotificationPermissionCubit extends Cubit<NotificationPermissionState> {
  NotificationPermissionCubit(
    this._getPermission,
    this._requestPermission,
    this._openSettings,
  ) : super(const NotificationPermissionState());

  final GetNotificationPermission _getPermission;
  final RequestNotificationPermission _requestPermission;
  final OpenNotificationSettings _openSettings;

  Future<void> load() async {
    if (state.isRequesting) {
      return;
    }
    emit(state.copyWith(isLoading: true, clearFailure: true));
    final result = await _getPermission(const NoParams());
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(isLoading: false, failure: failure),
      ),
      (status) => emit(
        state.copyWith(
          status: status,
          isLoading: false,
          clearFailure: true,
        ),
      ),
    );
  }

  Future<void> request() async {
    if (state.isRequesting || state.isLoading) {
      return;
    }
    emit(state.copyWith(isRequesting: true, clearFailure: true));
    final result = await _requestPermission(const NoParams());
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(isRequesting: false, failure: failure),
      ),
      (status) => emit(
        state.copyWith(
          status: status,
          isRequesting: false,
          clearFailure: true,
        ),
      ),
    );
  }

  Future<void> openSettings() async {
    final result = await _openSettings(const NoParams());
    if (isClosed) {
      return;
    }
    final failure = result.fold((failure) => failure, (_) => null);
    if (failure != null) {
      emit(state.copyWith(failure: failure));
    }
  }
}
