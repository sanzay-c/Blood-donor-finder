import 'dart:async';

import 'package:blood_donor_finder/core/error/failure_code.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/events/request_refresh_signal.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_record.dart';
import 'package:blood_donor_finder/features/history/domain/usecases/list_my_donations.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

enum HistoryDonationsStatus { initial, loading, ready, empty, failure, offline }

class HistoryDonationsState extends Equatable {
  const HistoryDonationsState({
    this.status = HistoryDonationsStatus.initial,
    this.items = const [],
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.failureCode,
    this.loadMoreFailureCode,
    this.refreshFailureCode,
  });

  final HistoryDonationsStatus status;
  final List<DonationRecord> items;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isRefreshing;
  final String? failureCode;
  final String? loadMoreFailureCode;
  final String? refreshFailureCode;

  HistoryDonationsState copyWith({
    HistoryDonationsStatus? status,
    List<DonationRecord>? items,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isRefreshing,
    Object? failureCode = _unset,
    Object? loadMoreFailureCode = _unset,
    Object? refreshFailureCode = _unset,
  }) {
    return HistoryDonationsState(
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

@injectable
class HistoryDonationsCubit extends Cubit<HistoryDonationsState> {
  HistoryDonationsCubit(this._listMyDonations, this._refreshSignal)
    : super(const HistoryDonationsState()) {
    _refreshSubscription = _refreshSignal.stream.listen((_) {
      if (!isClosed && state.status != HistoryDonationsStatus.initial) {
        unawaited(refresh());
      }
    });
  }

  final ListMyDonations _listMyDonations;
  final RequestRefreshSignal _refreshSignal;

  StreamSubscription<void>? _refreshSubscription;
  int _generation = 0;
  int _nextOffset = 0;

  Future<void> load() async {
    final generation = ++_generation;
    _nextOffset = 0;
    emit(const HistoryDonationsState(status: HistoryDonationsStatus.loading));
    final result = await _listMyDonations(const ListMyDonationsParams());
    if (isClosed || generation != _generation) {
      return;
    }
    result.fold(
      (failure) => emit(
        HistoryDonationsState(
          status: failure is NetworkFailure
              ? HistoryDonationsStatus.offline
              : HistoryDonationsStatus.failure,
          failureCode: failureCode(failure),
        ),
      ),
      (page) {
        _nextOffset = page.items.length;
        emit(
          HistoryDonationsState(
            status: page.items.isEmpty
                ? HistoryDonationsStatus.empty
                : HistoryDonationsStatus.ready,
            items: page.items,
            hasMore: page.hasMore,
          ),
        );
      },
    );
  }

  Future<void> retry() => state.items.isEmpty ? load() : refresh();

  Future<void> refresh() async {
    if (state.status == HistoryDonationsStatus.initial ||
        state.status == HistoryDonationsStatus.loading ||
        state.items.isEmpty) {
      await load();
      return;
    }
    if (state.isRefreshing) {
      return;
    }
    final generation = ++_generation;
    emit(state.copyWith(isRefreshing: true, refreshFailureCode: null));
    final result = await _listMyDonations(const ListMyDonationsParams());
    if (isClosed || generation != _generation) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          isRefreshing: false,
          refreshFailureCode: failureCode(failure),
        ),
      ),
      (page) {
        _nextOffset = page.items.length;
        if (page.items.isEmpty) {
          emit(
            const HistoryDonationsState(status: HistoryDonationsStatus.empty),
          );
          return;
        }
        emit(
          HistoryDonationsState(
            status: HistoryDonationsStatus.ready,
            items: page.items,
            hasMore: page.hasMore,
          ),
        );
      },
    );
  }

  Future<void> loadMore() async {
    if (isClosed ||
        state.status != HistoryDonationsStatus.ready ||
        !state.hasMore ||
        state.isLoadingMore ||
        state.isRefreshing) {
      return;
    }
    final generation = _generation;
    emit(state.copyWith(isLoadingMore: true, loadMoreFailureCode: null));
    final result = await _listMyDonations(
      ListMyDonationsParams(offset: _nextOffset),
    );
    if (isClosed || generation != _generation) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoadingMore: false,
          loadMoreFailureCode: failureCode(failure),
        ),
      ),
      (page) {
        _nextOffset += page.items.length;
        final existing = state.items.map((item) => item.id).toSet();
        final appended = page.items
            .where((item) => existing.add(item.id))
            .toList(growable: false);
        emit(
          HistoryDonationsState(
            status: HistoryDonationsStatus.ready,
            items: List.unmodifiable([...state.items, ...appended]),
            hasMore: page.items.isEmpty ? false : page.hasMore,
          ),
        );
      },
    );
  }

  Future<void> retryLoadMore() => loadMore();

  @override
  Future<void> close() async {
    _generation++;
    await _refreshSubscription?.cancel();
    _refreshSubscription = null;
    return super.close();
  }
}
