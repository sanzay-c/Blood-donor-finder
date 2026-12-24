import 'dart:async';

import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_donor.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_page.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/list_admin_donors.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AdminDonorsStatus { loading, success, empty, failure }

class AdminDonorsState extends Equatable {
  const AdminDonorsState({
    this.status = AdminDonorsStatus.loading,
    this.page,
    this.search = '',
    this.filter = AdminDonorFilter.all,
    this.failure,
  });

  final AdminDonorsStatus status;
  final AdminPage<AdminDonorSummary>? page;
  final String search;
  final AdminDonorFilter filter;
  final Failure? failure;

  @override
  List<Object?> get props => [status, page, search, filter, failure];
}

class AdminDonorsCubit extends Cubit<AdminDonorsState> {
  AdminDonorsCubit(this._listDonors) : super(const AdminDonorsState());

  static const int pageSize = 20;
  static const Duration searchDebounce = Duration(milliseconds: 350);

  final ListAdminDonors _listDonors;
  Timer? _debounce;
  int _sequence = 0;

  Future<void> load() => _load(
    search: state.search,
    offset: state.page?.offset ?? 0,
    filter: state.filter,
  );

  Future<void> retry() => load();

  void setFilter(AdminDonorFilter filter) {
    if (filter == state.filter) {
      return;
    }
    _load(search: state.search, offset: 0, filter: filter);
  }

  void search(String rawQuery) {
    final query = rawQuery.trim();
    if (query == state.search) {
      return;
    }
    _debounce?.cancel();
    _sequence++;
    _debounce = Timer(searchDebounce, () {
      _load(search: query, offset: 0, filter: state.filter);
    });
    if (state.status != AdminDonorsStatus.loading) {
      emit(
        AdminDonorsState(
          status: AdminDonorsStatus.loading,
          search: state.search,
          filter: state.filter,
          page: state.page,
        ),
      );
    }
  }

  Future<void> nextPage() async {
    final page = state.page;
    if (page == null || !page.hasNext) {
      return;
    }
    await _load(
      search: state.search,
      offset: page.offset + pageSize,
      filter: state.filter,
    );
  }

  Future<void> previousPage() async {
    final page = state.page;
    if (page == null || !page.hasPrevious) {
      return;
    }
    final target = page.offset - pageSize;
    await _load(
      search: state.search,
      offset: target < 0 ? 0 : target,
      filter: state.filter,
    );
  }

  Future<void> _load({
    required String search,
    required int offset,
    required AdminDonorFilter filter,
  }) async {
    _debounce?.cancel();
    final sequence = ++_sequence;
    emit(
      AdminDonorsState(
        status: AdminDonorsStatus.loading,
        search: search,
        filter: filter,
        page: state.page,
      ),
    );
    final result = await _listDonors(
      ListAdminDonorsParams(
        filter: filter,
        search: search,
        limit: pageSize,
        offset: offset,
      ),
    );
    if (isClosed || sequence != _sequence) {
      return;
    }
    result.fold(
      (failure) => emit(
        AdminDonorsState(
          status: AdminDonorsStatus.failure,
          search: search,
          filter: filter,
          failure: failure,
        ),
      ),
      (page) => emit(
        AdminDonorsState(
          status: page.items.isEmpty
              ? AdminDonorsStatus.empty
              : AdminDonorsStatus.success,
          page: page,
          search: search,
          filter: filter,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
