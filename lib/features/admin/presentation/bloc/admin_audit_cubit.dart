import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_audit_entry.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_page.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/list_admin_audit.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AdminAuditStatus { loading, success, empty, failure }

class AdminAuditState extends Equatable {
  const AdminAuditState({
    this.status = AdminAuditStatus.loading,
    this.page,
    this.failure,
  });

  final AdminAuditStatus status;
  final AdminPage<AdminAuditEntry>? page;
  final Failure? failure;

  @override
  List<Object?> get props => [status, page, failure];
}

class AdminAuditCubit extends Cubit<AdminAuditState> {
  AdminAuditCubit(this._listAudit) : super(const AdminAuditState());

  static const int pageSize = 20;

  final ListAdminAudit _listAudit;
  int _sequence = 0;

  Future<void> load() => _load(offset: state.page?.offset ?? 0);

  Future<void> retry() => load();

  Future<void> nextPage() async {
    final page = state.page;
    if (page == null || !page.hasNext) {
      return;
    }
    await _load(offset: page.offset + pageSize);
  }

  Future<void> previousPage() async {
    final page = state.page;
    if (page == null || !page.hasPrevious) {
      return;
    }
    final target = page.offset - pageSize;
    await _load(offset: target < 0 ? 0 : target);
  }

  Future<void> _load({required int offset}) async {
    final sequence = ++_sequence;
    emit(AdminAuditState(status: AdminAuditStatus.loading, page: state.page));
    final result = await _listAudit(
      ListAdminAuditParams(limit: pageSize, offset: offset),
    );
    if (isClosed || sequence != _sequence) {
      return;
    }
    result.fold(
      (failure) => emit(
        AdminAuditState(status: AdminAuditStatus.failure, failure: failure),
      ),
      (page) => emit(
        AdminAuditState(
          status: page.items.isEmpty
              ? AdminAuditStatus.empty
              : AdminAuditStatus.success,
          page: page,
        ),
      ),
    );
  }
}
