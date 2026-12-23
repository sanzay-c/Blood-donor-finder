import 'dart:async';

import 'package:blood_donor_finder/core/error/failure_code.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/events/request_refresh_signal.dart';
import 'package:blood_donor_finder/features/incoming/domain/constants/incoming_constants.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_filter.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_request.dart';
import 'package:blood_donor_finder/features/incoming/domain/usecases/list_incoming_requests.dart';
import 'package:blood_donor_finder/features/history/domain/constants/history_constants.dart';
import 'package:blood_donor_finder/features/request/domain/entities/match_summary.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_status.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

enum PendingConfirmationsStatus {
  initial,
  loading,
  ready,
  empty,
  failure,
  offline,
}

class PendingConfirmationsState extends Equatable {
  const PendingConfirmationsState({
    this.status = PendingConfirmationsStatus.initial,
    this.items = const [],
    this.isRefreshing = false,
    this.failureCode,
    this.refreshFailureCode,
  });

  final PendingConfirmationsStatus status;
  final List<IncomingRequest> items;
  final bool isRefreshing;
  final String? failureCode;
  final String? refreshFailureCode;

  PendingConfirmationsState copyWith({
    PendingConfirmationsStatus? status,
    List<IncomingRequest>? items,
    bool? isRefreshing,
    Object? failureCode = _unset,
    Object? refreshFailureCode = _unset,
  }) {
    return PendingConfirmationsState(
      status: status ?? this.status,
      items: items ?? this.items,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      failureCode: identical(failureCode, _unset)
          ? this.failureCode
          : failureCode as String?,
      refreshFailureCode: identical(refreshFailureCode, _unset)
          ? this.refreshFailureCode
          : refreshFailureCode as String?,
    );
  }

  @override
  List<Object?> get props => [
    status,
    items,
    isRefreshing,
    failureCode,
    refreshFailureCode,
  ];
}

const Object _unset = Object();

@injectable
class PendingConfirmationsCubit extends Cubit<PendingConfirmationsState> {
  PendingConfirmationsCubit(this._listIncomingRequests, this._refreshSignal)
    : super(const PendingConfirmationsState()) {
    _refreshSubscription = _refreshSignal.stream.listen((_) {
      if (!isClosed && state.status != PendingConfirmationsStatus.initial) {
        unawaited(refresh());
      }
    });
  }

  final ListIncomingRequests _listIncomingRequests;
  final RequestRefreshSignal _refreshSignal;

  StreamSubscription<void>? _refreshSubscription;
  int _generation = 0;

  Future<void> load() async {
    final generation = ++_generation;
    emit(
      const PendingConfirmationsState(
        status: PendingConfirmationsStatus.loading,
      ),
    );
    final result = await _fetchAccepted();
    if (isClosed || generation != _generation) {
      return;
    }
    result.fold(
      (failure) => emit(
        PendingConfirmationsState(
          status: failure is NetworkFailure
              ? PendingConfirmationsStatus.offline
              : PendingConfirmationsStatus.failure,
          failureCode: failureCode(failure),
        ),
      ),
      (items) => emit(
        PendingConfirmationsState(
          status: items.isEmpty
              ? PendingConfirmationsStatus.empty
              : PendingConfirmationsStatus.ready,
          items: items,
        ),
      ),
    );
  }

  Future<void> retry() => state.items.isEmpty ? load() : refresh();

  Future<void> refresh() async {
    if (state.status == PendingConfirmationsStatus.initial ||
        state.status == PendingConfirmationsStatus.loading ||
        state.items.isEmpty) {
      await load();
      return;
    }
    if (state.isRefreshing) {
      return;
    }
    final generation = ++_generation;
    emit(state.copyWith(isRefreshing: true, refreshFailureCode: null));
    final result = await _fetchAccepted();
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
      (items) => emit(
        PendingConfirmationsState(
          status: items.isEmpty
              ? PendingConfirmationsStatus.empty
              : PendingConfirmationsStatus.ready,
          items: items,
        ),
      ),
    );
  }

  Future<Either<Failure, List<IncomingRequest>>> _fetchAccepted() async {
    final items = <IncomingRequest>[];
    final seen = <String>{};
    var offset = 0;
    while (offset <= historyMaxOffset) {
      final result = await _listIncomingRequests(
        ListIncomingRequestsParams(
          filter: IncomingFilter.accepted,
          limit: IncomingConstants.maxLimit,
          offset: offset,
        ),
      );
      final failure = result.fold<Failure?>((value) => value, (_) => null);
      if (failure != null) {
        return Left(failure);
      }
      final page = result.getRight().toNullable();
      if (page == null) {
        return const Left(UnknownFailure());
      }
      for (final request in page.items) {
        final waiting =
            request.matchStatus == MatchStatus.accepted &&
            request.requestStatus == RequestStatus.open;
        if (waiting && seen.add(request.matchId)) {
          items.add(request);
        }
      }
      if (!page.hasMore || page.items.isEmpty) {
        break;
      }
      offset += page.items.length;
    }
    return Right(List.unmodifiable(items));
  }

  @override
  Future<void> close() async {
    _generation++;
    await _refreshSubscription?.cancel();
    _refreshSubscription = null;
    return super.close();
  }
}
