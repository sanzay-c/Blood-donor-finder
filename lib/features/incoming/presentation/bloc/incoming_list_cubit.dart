import 'dart:async';

import 'package:blood_donor_finder/core/error/failure_code.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/incoming/domain/constants/incoming_constants.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_filter.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_page_result.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_request.dart';
import 'package:blood_donor_finder/features/incoming/domain/usecases/list_incoming_requests.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

enum IncomingListStatus { initial, loading, ready, empty, failure, offline }

class IncomingListState extends Equatable {
  const IncomingListState({
    this.status = IncomingListStatus.initial,
    this.filter = IncomingFilter.pending,
    this.items = const [],
    this.hasMore = false,
    this.isLoadingMore = false,
    this.failureCode,
    this.loadMoreFailureCode,
    this.pendingCount,
    this.pendingCountFailureCode,
    this.isOffline = false,
  });

  final IncomingListStatus status;
  final IncomingFilter filter;
  final List<IncomingRequest> items;
  final bool hasMore;
  final bool isLoadingMore;
  final String? failureCode;
  final String? loadMoreFailureCode;
  final int? pendingCount;
  final String? pendingCountFailureCode;
  final bool isOffline;

  IncomingListState copyWith({
    IncomingListStatus? status,
    IncomingFilter? filter,
    List<IncomingRequest>? items,
    bool? hasMore,
    bool? isLoadingMore,
    Object? failureCode = _unset,
    Object? loadMoreFailureCode = _unset,
    Object? pendingCount = _unset,
    Object? pendingCountFailureCode = _unset,
    bool? isOffline,
  }) {
    return IncomingListState(
      status: status ?? this.status,
      filter: filter ?? this.filter,
      items: items ?? this.items,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      failureCode: identical(failureCode, _unset)
          ? this.failureCode
          : failureCode as String?,
      loadMoreFailureCode: identical(loadMoreFailureCode, _unset)
          ? this.loadMoreFailureCode
          : loadMoreFailureCode as String?,
      pendingCount: identical(pendingCount, _unset)
          ? this.pendingCount
          : pendingCount as int?,
      pendingCountFailureCode: identical(pendingCountFailureCode, _unset)
          ? this.pendingCountFailureCode
          : pendingCountFailureCode as String?,
      isOffline: isOffline ?? this.isOffline,
    );
  }

  @override
  List<Object?> get props => [
    status,
    filter,
    items,
    hasMore,
    isLoadingMore,
    failureCode,
    loadMoreFailureCode,
    pendingCount,
    pendingCountFailureCode,
    isOffline,
  ];
}

const Object _unset = Object();

@injectable
class IncomingListCubit extends Cubit<IncomingListState> {
  IncomingListCubit(this._listIncomingRequests)
    : super(const IncomingListState());

  final ListIncomingRequests _listIncomingRequests;
  int _loadGeneration = 0;
  Future<void>? _pendingCountFuture;

  Future<void> load() async {
    if (state.status != IncomingListStatus.initial) {
      return;
    }
    unawaited(refreshPendingCount());
    await _loadPage(reset: true, showLoading: true);
  }

  Future<void> refresh() async {
    unawaited(refreshPendingCount());
    await _loadPage(reset: true, showLoading: state.items.isEmpty);
  }

  Future<void> setFilter(IncomingFilter filter) async {
    if (filter == state.filter && state.status != IncomingListStatus.initial) {
      return;
    }
    emit(
      state.copyWith(
        filter: filter,
        items: const [],
        hasMore: false,
        isLoadingMore: false,
        failureCode: null,
        loadMoreFailureCode: null,
        isOffline: false,
      ),
    );
    await _loadPage(reset: true, showLoading: true);
  }

  Future<void> loadMore() async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.status == IncomingListStatus.loading ||
        state.status == IncomingListStatus.failure ||
        state.status == IncomingListStatus.offline) {
      return;
    }
    final generation = _loadGeneration;
    emit(state.copyWith(isLoadingMore: true, loadMoreFailureCode: null));
    final result = await _listIncomingRequests(
      ListIncomingRequestsParams(
        filter: state.filter,
        limit: IncomingConstants.pageSize,
        offset: state.items.length,
      ),
    );
    if (isClosed || generation != _loadGeneration) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoadingMore: false,
          loadMoreFailureCode: failureCode(failure),
          isOffline: failure is NetworkFailure,
        ),
      ),
      (page) {
        final items = [...state.items, ...page.items];
        emit(
          state.copyWith(
            status: items.isEmpty
                ? IncomingListStatus.empty
                : IncomingListStatus.ready,
            items: List.unmodifiable(items),
            hasMore: page.hasMore,
            isLoadingMore: false,
            loadMoreFailureCode: null,
            isOffline: false,
          ),
        );
      },
    );
  }

  Future<void> retryLoadMore() => loadMore();

  Future<void> refreshPendingCount() {
    final active = _pendingCountFuture;
    if (active != null) {
      return active;
    }
    final future = _loadPendingCount();
    _pendingCountFuture = future;
    return future.whenComplete(() {
      _pendingCountFuture = null;
    });
  }

  Future<void> _loadPendingCount() async {
    var count = 0;
    var offset = 0;
    while (!isClosed) {
      final result = await _listIncomingRequests(
        ListIncomingRequestsParams(
          filter: IncomingFilter.pending,
          limit: IncomingConstants.maxLimit,
          offset: offset,
        ),
      );
      if (isClosed) {
        return;
      }
      final failure = result.fold<Failure?>((value) => value, (_) => null);
      if (failure != null) {
        emit(state.copyWith(pendingCountFailureCode: failureCode(failure)));
        return;
      }
      final currentPage = result.fold<IncomingPageResult?>(
        (_) => null,
        (value) => value,
      );
      if (currentPage == null ||
          (currentPage.hasMore && currentPage.items.isEmpty)) {
        emit(state.copyWith(pendingCountFailureCode: 'server_error'));
        return;
      }
      count += currentPage.items.length;
      if (!currentPage.hasMore) {
        emit(
          state.copyWith(pendingCount: count, pendingCountFailureCode: null),
        );
        return;
      }
      offset += currentPage.items.length;
    }
  }

  Future<void> _loadPage({
    required bool reset,
    required bool showLoading,
  }) async {
    final generation = ++_loadGeneration;
    final filter = state.filter;
    if (showLoading) {
      emit(
        state.copyWith(
          status: IncomingListStatus.loading,
          failureCode: null,
          loadMoreFailureCode: null,
          isLoadingMore: false,
          isOffline: false,
        ),
      );
    }
    final result = await _listIncomingRequests(
      ListIncomingRequestsParams(
        filter: filter,
        limit: IncomingConstants.pageSize,
        offset: reset ? 0 : state.items.length,
      ),
    );
    if (isClosed || generation != _loadGeneration) {
      return;
    }
    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: failure is NetworkFailure
                ? IncomingListStatus.offline
                : IncomingListStatus.failure,
            items: reset ? const [] : state.items,
            hasMore: reset ? false : state.hasMore,
            failureCode: failureCode(failure),
            isOffline: failure is NetworkFailure,
          ),
        );
      },
      (page) {
        final items = reset ? page.items : [...state.items, ...page.items];
        emit(
          state.copyWith(
            status: items.isEmpty
                ? IncomingListStatus.empty
                : IncomingListStatus.ready,
            items: List.unmodifiable(items),
            hasMore: page.hasMore,
            failureCode: null,
            loadMoreFailureCode: null,
            isLoadingMore: false,
            isOffline: false,
          ),
        );
      },
    );
  }
}
