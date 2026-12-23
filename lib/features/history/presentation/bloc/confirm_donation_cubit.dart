import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failure_code.dart';
import 'package:blood_donor_finder/core/events/request_refresh_signal.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/history/domain/usecases/mark_donated.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/get_donation_gap_days.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

enum ConfirmDonationStatus {
  idle,
  loadingGap,
  gapFailure,
  submitting,
  success,
  failure,
}

class ConfirmDonationState extends Equatable {
  const ConfirmDonationState({
    this.status = ConfirmDonationStatus.idle,
    this.gapDays,
    this.matchId,
    this.failureCode,
  });

  final ConfirmDonationStatus status;
  final int? gapDays;
  final String? matchId;
  final String? failureCode;

  bool get isBusy =>
      status == ConfirmDonationStatus.loadingGap ||
      status == ConfirmDonationStatus.submitting ||
      status == ConfirmDonationStatus.success;

  ConfirmDonationState copyWith({
    ConfirmDonationStatus? status,
    int? gapDays,
    String? matchId,
    Object? failureCode = _unset,
  }) {
    return ConfirmDonationState(
      status: status ?? this.status,
      gapDays: gapDays ?? this.gapDays,
      matchId: matchId ?? this.matchId,
      failureCode: identical(failureCode, _unset)
          ? this.failureCode
          : failureCode as String?,
    );
  }

  @override
  List<Object?> get props => [status, gapDays, matchId, failureCode];
}

const Object _unset = Object();

@injectable
class ConfirmDonationCubit extends Cubit<ConfirmDonationState> {
  ConfirmDonationCubit(
    this._getDonationGapDays,
    this._markDonated,
    this._refreshSignal,
  ) : super(const ConfirmDonationState());

  final GetDonationGapDays _getDonationGapDays;
  final MarkDonated _markDonated;
  final RequestRefreshSignal _refreshSignal;

  Future<bool> loadGapDays() async {
    if (isClosed || state.isBusy) {
      return false;
    }
    if (state.gapDays != null) {
      if (state.status == ConfirmDonationStatus.gapFailure) {
        emit(
          state.copyWith(status: ConfirmDonationStatus.idle, failureCode: null),
        );
      }
      return true;
    }
    emit(
      state.copyWith(
        status: ConfirmDonationStatus.loadingGap,
        failureCode: null,
      ),
    );
    final result = await _getDonationGapDays(const NoParams());
    if (isClosed) {
      return false;
    }
    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: ConfirmDonationStatus.gapFailure,
            failureCode: failureCode(failure),
          ),
        );
        return false;
      },
      (days) {
        emit(
          state.copyWith(
            status: ConfirmDonationStatus.idle,
            gapDays: days,
            failureCode: null,
          ),
        );
        return true;
      },
    );
  }

  Future<bool> markDonated(String matchId) async {
    final id = matchId.trim();
    if (isClosed || id.isEmpty || state.isBusy || state.gapDays == null) {
      return false;
    }
    emit(
      ConfirmDonationState(
        status: ConfirmDonationStatus.submitting,
        gapDays: state.gapDays,
        matchId: id,
      ),
    );
    final result = await _markDonated(id);
    if (isClosed) {
      return false;
    }
    return result.fold(
      (failure) {
        final code = failureCode(failure);
        if (_isStale(code)) {
          _refreshSignal.notify();
        }
        emit(
          ConfirmDonationState(
            status: ConfirmDonationStatus.failure,
            gapDays: state.gapDays,
            matchId: id,
            failureCode: code,
          ),
        );
        return false;
      },
      (_) {
        emit(
          ConfirmDonationState(
            status: ConfirmDonationStatus.success,
            gapDays: state.gapDays,
            matchId: id,
          ),
        );
        _refreshSignal.notify();
        return true;
      },
    );
  }

  void clearOutcome() {
    if (isClosed) {
      return;
    }
    if (state.status == ConfirmDonationStatus.failure ||
        state.status == ConfirmDonationStatus.gapFailure ||
        state.status == ConfirmDonationStatus.success) {
      emit(
        ConfirmDonationState(
          status: ConfirmDonationStatus.idle,
          gapDays: state.gapDays,
        ),
      );
    }
  }

  bool _isStale(String code) {
    return code == BackendErrorCode.notAllowed ||
        code == BackendErrorCode.requestClosed ||
        code == BackendErrorCode.requestNotFound ||
        code == BackendErrorCode.matchNotFound ||
        code == BackendErrorCode.alreadyResponded ||
        code == BackendErrorCode.invalidStatus;
  }
}
