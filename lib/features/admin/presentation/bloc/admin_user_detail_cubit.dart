import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_donor.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/get_admin_user.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/set_donor_verified.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/set_user_suspended.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const Object _unset = Object();

enum AdminUserDetailStatus { loading, success, failure }

class AdminUserDetailState extends Equatable {
  const AdminUserDetailState({
    required this.userId,
    this.status = AdminUserDetailStatus.loading,
    this.detail,
    this.failure,
    this.isMutating = false,
    this.actionFailureCode,
  });

  final String userId;
  final AdminUserDetailStatus status;
  final AdminUserDetail? detail;
  final Failure? failure;
  final bool isMutating;
  final String? actionFailureCode;

  AdminUserDetailState copyWith({
    AdminUserDetailStatus? status,
    AdminUserDetail? detail,
    Failure? failure,
    bool? isMutating,
    Object? actionFailureCode = _unset,
  }) {
    return AdminUserDetailState(
      userId: userId,
      status: status ?? this.status,
      detail: detail ?? this.detail,
      failure: failure ?? this.failure,
      isMutating: isMutating ?? this.isMutating,
      actionFailureCode: identical(actionFailureCode, _unset)
          ? this.actionFailureCode
          : actionFailureCode as String?,
    );
  }

  @override
  List<Object?> get props => [
    userId,
    status,
    detail,
    failure,
    isMutating,
    actionFailureCode,
  ];
}

class AdminUserDetailCubit extends Cubit<AdminUserDetailState> {
  AdminUserDetailCubit(
    this._getUser,
    this._setDonorVerified,
    this._setUserSuspended, {
    required String userId,
  }) : super(AdminUserDetailState(userId: userId));

  final GetAdminUser _getUser;
  final SetDonorVerified _setDonorVerified;
  final SetUserSuspended _setUserSuspended;

  Future<void> load() async {
    emit(AdminUserDetailState(userId: state.userId));
    final result = await _getUser(AdminUserIdParams(userId: state.userId));
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(status: AdminUserDetailStatus.failure, failure: failure),
      ),
      (detail) => emit(
        state.copyWith(status: AdminUserDetailStatus.success, detail: detail),
      ),
    );
  }

  Future<bool> setDonorVerified(bool verified) async {
    final detail = state.detail;
    if (state.isMutating || detail == null) {
      return false;
    }
    emit(state.copyWith(isMutating: true, actionFailureCode: null));
    final result = await _setDonorVerified(
      SetDonorVerifiedParams(userId: detail.id, verified: verified),
    );
    if (isClosed) {
      return false;
    }
    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            isMutating: false,
            actionFailureCode: errorCodeOf(failure),
          ),
        );
        return false;
      },
      (_) {
        emit(
          state.copyWith(
            isMutating: false,
            detail: detail.copyWith(isVerified: verified),
          ),
        );
        return true;
      },
    );
  }

  Future<bool> setSuspended({
    required bool suspended,
    required String reason,
  }) async {
    final detail = state.detail;
    if (state.isMutating || detail == null) {
      return false;
    }
    final trimmedReason = reason.trim();
    if (suspended && trimmedReason.isEmpty) {
      emit(state.copyWith(actionFailureCode: BackendErrorCode.reasonRequired));
      return false;
    }
    emit(state.copyWith(isMutating: true, actionFailureCode: null));
    final result = await _setUserSuspended(
      SetUserSuspendedParams(
        userId: detail.id,
        suspended: suspended,
        reason: trimmedReason,
      ),
    );
    if (isClosed) {
      return false;
    }
    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            isMutating: false,
            actionFailureCode: errorCodeOf(failure),
          ),
        );
        return false;
      },
      (_) {
        emit(
          state.copyWith(
            isMutating: false,
            detail: detail.copyWith(isSuspended: suspended),
          ),
        );
        return true;
      },
    );
  }

  void clearActionError() {
    if (state.actionFailureCode != null) {
      emit(state.copyWith(actionFailureCode: null));
    }
  }
}
