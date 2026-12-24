import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/report_reason.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/safety_role.dart';
import 'package:blood_donor_finder/features/safety/domain/usecases/get_reasons_for_role.dart';
import 'package:blood_donor_finder/features/safety/domain/usecases/report_match.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

enum ReportStatus { editing, submitting, success, failure }

class ReportState extends Equatable {
  const ReportState({
    this.reason,
    this.details = '',
    this.alsoBlock = false,
    this.alsoBlockTouched = false,
    this.status = ReportStatus.editing,
    this.failure,
    this.reasonRequired = false,
    this.blockedOnSuccess = false,
  });

  final ReportReason? reason;
  final String details;
  final bool alsoBlock;
  final bool alsoBlockTouched;
  final ReportStatus status;
  final Failure? failure;
  final bool reasonRequired;
  final bool blockedOnSuccess;

  bool get isSubmitting => status == ReportStatus.submitting;
  bool get isSuccess => status == ReportStatus.success;
  bool get detailsTooLong =>
      details.trim().runes.length > ReportMatch.maxDetailsLength;
  bool get hasDraft => reason != null || details.trim().isNotEmpty;

  ReportState copyWith({
    ReportReason? reason,
    String? details,
    bool? alsoBlock,
    bool? alsoBlockTouched,
    ReportStatus? status,
    Object? failure = _unset,
    bool? reasonRequired,
    bool? blockedOnSuccess,
  }) {
    return ReportState(
      reason: reason ?? this.reason,
      details: details ?? this.details,
      alsoBlock: alsoBlock ?? this.alsoBlock,
      alsoBlockTouched: alsoBlockTouched ?? this.alsoBlockTouched,
      status: status ?? this.status,
      failure: identical(failure, _unset) ? this.failure : failure as Failure?,
      reasonRequired: reasonRequired ?? this.reasonRequired,
      blockedOnSuccess: blockedOnSuccess ?? this.blockedOnSuccess,
    );
  }

  @override
  List<Object?> get props => [
    reason,
    details,
    alsoBlock,
    alsoBlockTouched,
    status,
    failure,
    reasonRequired,
    blockedOnSuccess,
  ];
}

const Object _unset = Object();

@injectable
class ReportCubit extends Cubit<ReportState> {
  ReportCubit(this._getReasonsForRole, this._reportMatch)
    : super(const ReportState());

  final GetReasonsForRole _getReasonsForRole;
  final ReportMatch _reportMatch;

  List<ReportReason> reasonsFor(SafetyRole role) => _getReasonsForRole(role);

  void selectReason(ReportReason reason) {
    if (state.isSubmitting || state.isSuccess) {
      return;
    }
    emit(
      state.copyWith(
        reason: reason,
        alsoBlock: state.alsoBlockTouched
            ? state.alsoBlock
            : reason.defaultsToBlock,
        reasonRequired: false,
        status: ReportStatus.editing,
        failure: null,
      ),
    );
  }

  void setDetails(String details) {
    if (state.isSubmitting || state.isSuccess) {
      return;
    }
    emit(
      state.copyWith(
        details: details,
        status: ReportStatus.editing,
        failure: null,
      ),
    );
  }

  void setAlsoBlock(bool value) {
    if (state.isSubmitting || state.isSuccess) {
      return;
    }
    emit(
      state.copyWith(
        alsoBlock: value,
        alsoBlockTouched: true,
        status: ReportStatus.editing,
        failure: null,
      ),
    );
  }

  Future<bool> submit(String matchId) async {
    if (state.isSubmitting || state.isSuccess) {
      return false;
    }
    final reason = state.reason;
    if (reason == null) {
      emit(state.copyWith(reasonRequired: true));
      return false;
    }
    final shouldBlock = state.alsoBlock;
    emit(
      state.copyWith(
        status: ReportStatus.submitting,
        failure: null,
        reasonRequired: false,
      ),
    );
    final result = await _reportMatch(
      ReportMatchParams(
        matchId: matchId,
        reason: reason,
        details: state.details,
        block: shouldBlock,
      ),
    );
    if (isClosed) {
      return false;
    }
    return result.fold(
      (failure) {
        emit(state.copyWith(status: ReportStatus.failure, failure: failure));
        return false;
      },
      (_) {
        emit(
          state.copyWith(
            status: ReportStatus.success,
            failure: null,
            blockedOnSuccess: shouldBlock,
          ),
        );
        return true;
      },
    );
  }
}
