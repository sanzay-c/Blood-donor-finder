import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/events/request_refresh_signal.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_filter.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_summary.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/get_my_requests.dart';
import 'package:blood_donor_finder/features/request/presentation/bloc/request_failure_code.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

enum MyRequestsStatus { loading, ready, empty, failure, offline }

class MyRequestsState extends Equatable {
  const MyRequestsState({
    this.filter = RequestFilter.all,
    this.status = MyRequestsStatus.loading,
    this.items = const [],
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.failureCode,
    this.loadMoreFailureCode,
    this.refreshFailureCode,
  });

  final RequestFilter filter;
  final MyRequestsStatus status;
  final List<RequestSummary> items;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isRefreshing;
  final String? failureCode;
  final String? loadMoreFailureCode;
  final String? refreshFailureCode;

  bool get isOfflineWithItems =>
      items.isNotEmpty &&
      (refreshFailureCode == BackendErrorCode.networkError ||
          loadMoreFailureCode == BackendErrorCode.networkError);

  MyRequestsState copyWith({
    RequestFilter? filter,
    MyRequestsStatus? status,
    List<RequestSummary>? items,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isRefreshing,
    Object? failureCode = _unset,
    Object? loadMoreFailureCode = _unset,
    Object? refreshFailureCode = _unset,
  }) {
    return MyRequestsState(
      filter: filter ?? this.filter,
      status: status ?? this.status,
      items: items ?? this.items,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      failureCode: identical(failureCode, _unset)
          ? this.failureCode
          : failureCode as String?,
      loadMoreFailureCode: identical(loadMoreFailureCode, _unset)
          ? this.loadMoreFailureCode
          : loadMoreFailureCode as String?,
      refreshFailureCode: identical(refreshFailureCode, _unset)
          ? this.refreshFailureCode
          : refreshFailureCode as String?,
    );
  }

  @override
  List<Object?> get props => [
    filter,
    status,
    items,
    hasMore,
    isLoadingMore,
    isRefreshing,
    failureCode,
    loadMoreFailureCode,
    refreshFailureCode,
  ];
}

const Object _unset = Object();

/// Loads, filters, paginates and refreshes the owner's My Requests list.
@injectable
class MyRequestsCubit extends Cubit<MyRequestsState> {
  MyRequestsCubit(this._getMyRequests, this._refreshSignal)
    : super(const MyRequestsState()) {
    _refreshSubscription = _refreshSignal.stream.listen((_) {
      unawaited(refresh());
    });
  }

  final GetMyRequests _getMyRequests;
  final RequestRefreshSignal _refreshSignal;

  StreamSubscription<void>? _refreshSubscription;
  int _generation = 0;
  int _page = 0;

  Future<void> load() async {
    final generation = ++_generation;
    _page = 0;
    emit(
      state.copyWith(
        status: MyRequestsStatus.loading,
        items: const [],
        hasMore: false,
        isLoadingMore: false,
        isRefreshing: false,
        failureCode: null,
        loadMoreFailureCode: null,
        refreshFailureCode: null,
      ),
    );
    final result = await _getMyRequests(
      GetMyRequestsParams(filter: state.filter, page: 0),
    );
    if (isClosed || generation != _generation) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: failure is NetworkFailure
              ? MyRequestsStatus.offline
              : MyRequestsStatus.failure,
          items: const [],
          hasMore: false,
          failureCode: requestFailureCode(failure),
        ),
      ),
      (page) => emit(
        state.copyWith(
          status: page.items.isEmpty
              ? MyRequestsStatus.empty
              : MyRequestsStatus.ready,
          items: page.items,
          hasMore: page.hasMore,
          failureCode: null,
        ),
      ),
    );
  }

  Future<void> retry() => state.items.isNotEmpty ? refresh() : load();

  Future<void> setFilter(RequestFilter filter) {
    if (filter == state.filter) {
      return Future.value();
    }
    emit(
      state.copyWith(
        filter: filter,
        items: const [],
        hasMore: false,
        failureCode: null,
        loadMoreFailureCode: null,
        refreshFailureCode: null,
      ),
    );
    return load();
  }

  Future<void> refresh() async {
    if (state.status == MyRequestsStatus.loading || state.items.isEmpty) {
      return load();
    }
    final generation = ++_generation;
    emit(state.copyWith(isRefreshing: true, refreshFailureCode: null));
    final result = await _getMyRequests(
      GetMyRequestsParams(filter: state.filter, page: 0),
    );
    if (isClosed || generation != _generation) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          isRefreshing: false,
          refreshFailureCode: requestFailureCode(failure),
        ),
      ),
      (page) {
        _page = 0;
        emit(
          state.copyWith(
            status: page.items.isEmpty
                ? MyRequestsStatus.empty
                : MyRequestsStatus.ready,
            items: page.items,
            hasMore: page.hasMore,
            isRefreshing: false,
            refreshFailureCode: null,
            loadMoreFailureCode: null,
          ),
        );
      },
    );
  }

  Future<void> loadMore() async {
    if (isClosed ||
        state.status != MyRequestsStatus.ready ||
        !state.hasMore ||
        state.isLoadingMore ||
        state.isRefreshing) {
      return;
    }
    final generation = _generation;
    final nextPage = _page + 1;
    emit(state.copyWith(isLoadingMore: true, loadMoreFailureCode: null));
    final result = await _getMyRequests(
      GetMyRequestsParams(filter: state.filter, page: nextPage),
    );
    if (isClosed || generation != _generation) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoadingMore: false,
          loadMoreFailureCode: requestFailureCode(failure),
        ),
      ),
      (page) {
        _page = nextPage;
        final existingIds = state.items.map((request) => request.id).toSet();
        final appended = page.items
            .where((request) => existingIds.add(request.id))
            .toList(growable: false);
        emit(
          state.copyWith(
            items: List.unmodifiable([...state.items, ...appended]),
            hasMore: page.hasMore,
            isLoadingMore: false,
            loadMoreFailureCode: null,
          ),
        );
      },
    );
  }

  Future<void> retryLoadMore() => loadMore();

  void clearLoadMoreFailure() {
    if (state.loadMoreFailureCode != null && !isClosed) {
      emit(state.copyWith(loadMoreFailureCode: null));
    }
  }

  void clearRefreshFailure() {
    if (state.refreshFailureCode != null && !isClosed) {
      emit(state.copyWith(refreshFailureCode: null));
    }
  }

  @override
  Future<void> close() async {
    await _refreshSubscription?.cancel();
    _refreshSubscription = null;
    return super.close();
  }
}
