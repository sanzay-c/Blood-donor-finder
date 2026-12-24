import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/usecases/sign_out.dart';
import 'package:blood_donor_finder/features/notifications/domain/usecases/push_token_usecases.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/clear_user_local_data.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/delete_account.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/get_my_account.dart';
import 'package:blood_donor_finder/features/settings/domain/usecases/mark_account_deleted_notice.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

enum DeleteAccountStatus {
  loading,
  ready,
  confirming,
  deleting,
  success,
  failure,
  loadFailure,
}

class DeleteAccountState extends Equatable {
  const DeleteAccountState({
    this.status = DeleteAccountStatus.loading,
    this.email = '',
    this.failure,
  });

  final DeleteAccountStatus status;
  final String email;
  final Failure? failure;

  @override
  List<Object?> get props => [status, email, failure];
}

@injectable
class DeleteAccountCubit extends Cubit<DeleteAccountState> {
  DeleteAccountCubit(
    this._getMyAccount,
    this._deleteAccount,
    this._deleteLocalPushToken,
    this._markAccountDeletedNotice,
    this._signOut,
    this._clearUserLocalData,
  ) : super(const DeleteAccountState());

  final GetMyAccount _getMyAccount;
  final DeleteAccount _deleteAccount;
  final DeleteLocalPushToken _deleteLocalPushToken;
  final MarkAccountDeletedNotice _markAccountDeletedNotice;
  final SignOut _signOut;
  final ClearUserLocalData _clearUserLocalData;

  Future<void> load() async {
    if (state.status == DeleteAccountStatus.deleting ||
        state.status == DeleteAccountStatus.success) {
      return;
    }
    emit(const DeleteAccountState(status: DeleteAccountStatus.loading));
    final result = await _getMyAccount(const NoParams());
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        DeleteAccountState(
          status: DeleteAccountStatus.loadFailure,
          failure: failure,
        ),
      ),
      (profile) => emit(
        DeleteAccountState(
          status: DeleteAccountStatus.ready,
          email: profile.email?.trim() ?? '',
        ),
      ),
    );
  }

  void requestConfirmation() {
    if (state.status == DeleteAccountStatus.ready) {
      emit(
        DeleteAccountState(
          status: DeleteAccountStatus.confirming,
          email: state.email,
        ),
      );
    }
  }

  void cancelConfirmation() {
    if (state.status == DeleteAccountStatus.confirming) {
      emit(
        DeleteAccountState(
          status: DeleteAccountStatus.ready,
          email: state.email,
        ),
      );
    }
  }

  Future<void> confirmDeletion() async {
    if (state.status != DeleteAccountStatus.confirming) {
      return;
    }
    await _performDeletion();
  }

  Future<void> retry() async {
    if (state.status == DeleteAccountStatus.failure) {
      await _performDeletion();
    }
  }

  Future<void> _performDeletion() async {
    final email = state.email;
    emit(
      DeleteAccountState(
        status: DeleteAccountStatus.deleting,
        email: email,
      ),
    );
    final result = await _deleteAccount(const NoParams());
    final failure = result.fold((failure) => failure, (_) => null);
    if (failure != null) {
      if (!isClosed) {
        emit(
          DeleteAccountState(
            status: DeleteAccountStatus.failure,
            email: email,
            failure: failure,
          ),
        );
      }
      return;
    }

    await _cleanupAfterDeletion();
    if (!isClosed) {
      emit(
        DeleteAccountState(
          status: DeleteAccountStatus.success,
          email: email,
        ),
      );
    }
  }

  Future<void> _cleanupAfterDeletion() async {
    try {
      await _deleteLocalPushToken(const NoParams());
    } catch (_) {}
    try {
      await _markAccountDeletedNotice();
    } catch (_) {}
    try {
      await _signOut(const NoParams());
    } catch (_) {}
    try {
      await _clearUserLocalData(const NoParams());
    } catch (_) {}
  }
}
