import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_page.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_report.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/list_admin_reports.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AdminReportsStatus { loading, success, empty, failure }

class AdminReportsState extends Equatable {
  const AdminReportsState({
    this.status = AdminReportsStatus.loading,
    this.page,
    this.filter,
    this.failure,
  });

  final AdminReportsStatus status;
  final AdminPage<AdminReport>? page;
  final AdminReportStatus? filter;
  final Failure? failure;

  @override
  List<Object?> get props => [status, page, filter, failure];
}

class AdminReportsCubit extends Cubit<AdminReportsState> {
  AdminReportsCubit(this._listReports) : super(const AdminReportsState());

  static const int pageSize = 20;

  final ListAdminReports _listReports;
  int _sequence = 0;

  Future<void> load() =>
      _load(filter: state.filter, offset: state.page?.offset ?? 0);

  Future<void> retry() => load();

  Future<void> setFilter(AdminReportStatus? filter) async {
    if (filter == state.filter) {
      return;
    }
    await _load(filter: filter, offset: 0);
  }

  Future<void> nextPage() async {
    final page = state.page;
    if (page == null || !page.hasNext) {
      return;
    }
    await _load(filter: state.filter, offset: page.offset + pageSize);
  }

  Future<void> previousPage() async {
    final page = state.page;
    if (page == null || !page.hasPrevious) {
      return;
    }
    final target = page.offset - pageSize;
    await _load(filter: state.filter, offset: target < 0 ? 0 : target);
  }

  Future<void> _load({
    required AdminReportStatus? filter,
    required int offset,
  }) async {
    final sequence = ++_sequence;
    emit(
      AdminReportsState(
        status: AdminReportsStatus.loading,
        filter: filter,
        page: state.page,
      ),
    );
    final result = await _listReports(
      ListAdminReportsParams(status: filter, limit: pageSize, offset: offset),
    );
    if (isClosed || sequence != _sequence) {
      return;
    }
    result.fold(
      (failure) => emit(
        AdminReportsState(
          status: AdminReportsStatus.failure,
          filter: filter,
          failure: failure,
        ),
      ),
      (page) => emit(
        AdminReportsState(
          status: page.items.isEmpty
              ? AdminReportsStatus.empty
              : AdminReportsStatus.success,
          page: page,
          filter: filter,
        ),
      ),
    );
  }
}
