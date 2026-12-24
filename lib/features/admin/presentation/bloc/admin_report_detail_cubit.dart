import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_report.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/get_admin_report.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/update_admin_report.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const Object _unset = Object();

enum AdminReportDetailStatus { loading, success, failure }

class AdminReportDetailState extends Equatable {
  const AdminReportDetailState({
    required this.reportId,
    this.status = AdminReportDetailStatus.loading,
    this.report,
    this.failure,
    this.isUpdating = false,
    this.actionFailureCode,
  });

  final String reportId;
  final AdminReportDetailStatus status;
  final AdminReport? report;
  final Failure? failure;
  final bool isUpdating;
  final String? actionFailureCode;

  AdminReportDetailState copyWith({
    AdminReportDetailStatus? status,
    AdminReport? report,
    Failure? failure,
    bool? isUpdating,
    Object? actionFailureCode = _unset,
  }) {
    return AdminReportDetailState(
      reportId: reportId,
      status: status ?? this.status,
      report: report ?? this.report,
      failure: failure ?? this.failure,
      isUpdating: isUpdating ?? this.isUpdating,
      actionFailureCode: identical(actionFailureCode, _unset)
          ? this.actionFailureCode
          : actionFailureCode as String?,
    );
  }

  @override
  List<Object?> get props => [
    reportId,
    status,
    report,
    failure,
    isUpdating,
    actionFailureCode,
  ];
}

class AdminReportDetailCubit extends Cubit<AdminReportDetailState> {
  AdminReportDetailCubit(
    this._getReport,
    this._updateReport, {
    required String reportId,
  }) : super(AdminReportDetailState(reportId: reportId));

  static const int noteMaxLength = 500;

  final GetAdminReport _getReport;
  final UpdateAdminReport _updateReport;

  Future<void> load() async {
    emit(AdminReportDetailState(reportId: state.reportId));
    final result = await _getReport(
      AdminReportIdParams(reportId: state.reportId),
    );
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AdminReportDetailStatus.failure,
          failure: failure,
        ),
      ),
      (report) => emit(
        state.copyWith(status: AdminReportDetailStatus.success, report: report),
      ),
    );
  }

  Future<bool> update({required AdminReportStatus status, String? note}) async {
    final report = state.report;
    if (state.isUpdating || report == null) {
      return false;
    }
    final trimmed = note?.trim() ?? '';
    if (trimmed.length > noteMaxLength) {
      emit(state.copyWith(actionFailureCode: BackendErrorCode.noteTooLong));
      return false;
    }
    emit(state.copyWith(isUpdating: true, actionFailureCode: null));
    final result = await _updateReport(
      UpdateAdminReportParams(
        reportId: report.id,
        status: status,
        note: trimmed.isEmpty ? null : trimmed,
      ),
    );
    if (isClosed) {
      return false;
    }
    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            isUpdating: false,
            actionFailureCode: errorCodeOf(failure),
          ),
        );
        return false;
      },
      (_) {
        emit(
          state.copyWith(
            isUpdating: false,
            report: report.copyWith(
              status: status,
              note: trimmed,
              clearNote: trimmed.isEmpty,
            ),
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
