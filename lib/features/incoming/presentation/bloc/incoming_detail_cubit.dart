import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failure_code.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/incoming/domain/constants/incoming_constants.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_request.dart';
import 'package:blood_donor_finder/features/incoming/domain/usecases/get_incoming_request.dart';
import 'package:blood_donor_finder/features/incoming/domain/usecases/respond_to_request.dart';
import 'package:blood_donor_finder/features/incoming/domain/usecases/withdraw_acceptance.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/open_directions.dart';
import 'package:blood_donor_finder/features/request/domain/entities/match_summary.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

enum IncomingDetailStatus { loading, ready, notFound, failure, offline }

class IncomingDetailState extends Equatable {
  const IncomingDetailState({
    this.status = IncomingDetailStatus.loading,
    this.request,
    this.failureCode,
    this.actionFailureCode,
    this.isRefreshing = false,
    this.isSubmitting = false,
    this.isOffline = false,
    this.acceptedSuccessfully = false,
    this.withdrawnSuccessfully = false,
    this.now,
  });

  final IncomingDetailStatus status;
  final IncomingRequest? request;
  final String? failureCode;
  final String? actionFailureCode;
  final bool isRefreshing;
  final bool isSubmitting;
  final bool isOffline;
  final bool acceptedSuccessfully;
  final bool withdrawnSuccessfully;
  final DateTime? now;

  bool get canRespond =>
      request?.canRespond == true &&
      actionFailureCode != BackendErrorCode.requestClosed &&
      !isSubmitting &&
      !isRefreshing;

  bool get canWithdraw =>
      request?.canWithdraw == true &&
      actionFailureCode != BackendErrorCode.requestClosed &&
      !isSubmitting &&
      !isRefreshing;

  IncomingDetailState copyWith({
    IncomingDetailStatus? status,
    Object? request = _unset,
    Object? failureCode = _unset,
    Object? actionFailureCode = _unset,
    bool? isRefreshing,
    bool? isSubmitting,
    bool? isOffline,
    bool? acceptedSuccessfully,
    bool? withdrawnSuccessfully,
    Object? now = _unset,
  }) {
    return IncomingDetailState(
      status: status ?? this.status,
      request: identical(request, _unset)
          ? this.request
          : request as IncomingRequest?,
      failureCode: identical(failureCode, _unset)
          ? this.failureCode
          : failureCode as String?,
      actionFailureCode: identical(actionFailureCode, _unset)
          ? this.actionFailureCode
          : actionFailureCode as String?,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isOffline: isOffline ?? this.isOffline,
      acceptedSuccessfully: acceptedSuccessfully ?? this.acceptedSuccessfully,
      withdrawnSuccessfully:
          withdrawnSuccessfully ?? this.withdrawnSuccessfully,
      now: identical(now, _unset) ? this.now : now as DateTime?,
    );
  }

  @override
  List<Object?> get props => [
    status,
    request,
    failureCode,
    actionFailureCode,
    isRefreshing,
    isSubmitting,
    isOffline,
    acceptedSuccessfully,
    withdrawnSuccessfully,
    now,
  ];
}

const Object _unset = Object();

@injectable
class IncomingDetailCubit extends Cubit<IncomingDetailState> {
  IncomingDetailCubit(
    this._getIncomingRequest,
    this._respondToRequest,
    this._withdrawAcceptance,
    this._openDirections,
  ) : super(const IncomingDetailState());

  final GetIncomingRequest _getIncomingRequest;
  final RespondToRequest _respondToRequest;
  final WithdrawAcceptance _withdrawAcceptance;
  final OpenDirections _openDirections;

  String? _matchId;
  int _loadGeneration = 0;
  Timer? _pollTimer;
  bool _isVisible = true;
  bool _isFetching = false;

  Future<void> load(String matchId) async {
    _matchId = matchId.trim();
    _loadGeneration++;
    _stopPolling();
    emit(
      IncomingDetailState(
        status: IncomingDetailStatus.loading,
        now: DateTime.now(),
      ),
    );
    if (_matchId!.isEmpty) {
      emit(const IncomingDetailState(status: IncomingDetailStatus.notFound));
      return;
    }
    await _fetch(showLoading: true);
  }

  Future<void> retry() => load(_matchId ?? '');

  Future<void> refresh() async {
    if (_matchId == null || _matchId!.isEmpty || _isFetching) {
      return;
    }
    await _fetch(showLoading: false);
  }

  Future<void> setVisible(bool visible) async {
    if (_isVisible == visible) {
      return;
    }
    _isVisible = visible;
    if (!visible) {
      _stopPolling();
    } else if (state.request?.requestStatus.isTerminal == false) {
      await refresh();
      _startPollingIfNeeded();
    }
  }

  Future<bool> respond({required bool accept}) async {
    final request = state.request;
    final matchId = _matchId;
    if (request == null ||
        !request.canRespond ||
        state.isSubmitting ||
        matchId == null) {
      return false;
    }
    emit(state.copyWith(isSubmitting: true, actionFailureCode: null));
    final result = await _respondToRequest(
      RespondToRequestParams(matchId: matchId, accept: accept),
    );
    if (isClosed) {
      return false;
    }
    final failure = result.fold<Failure?>((value) => value, (_) => null);
    if (failure != null) {
      final code = failureCode(failure);
      emit(state.copyWith(isSubmitting: false, actionFailureCode: code));
      if (code == BackendErrorCode.requestFull ||
          code == BackendErrorCode.requestClosed ||
          code == BackendErrorCode.alreadyResponded ||
          code == BackendErrorCode.matchNotFound) {
        await refresh();
      }
      return false;
    }

    final updated = request.copyWith(
      matchStatus: accept ? MatchStatus.accepted : MatchStatus.declined,
      respondedAt: DateTime.now(),
    );
    emit(
      state.copyWith(
        status: IncomingDetailStatus.ready,
        request: updated,
        isSubmitting: false,
        actionFailureCode: null,
        acceptedSuccessfully: accept,
        withdrawnSuccessfully: false,
        now: DateTime.now(),
      ),
    );
    if (!accept) {
      _stopPolling();
    } else {
      await refresh();
    }
    return true;
  }

  Future<bool> withdraw() async {
    final request = state.request;
    final matchId = _matchId;
    if (request == null ||
        !request.canWithdraw ||
        state.isSubmitting ||
        matchId == null) {
      return false;
    }
    emit(state.copyWith(isSubmitting: true, actionFailureCode: null));
    final result = await _withdrawAcceptance(matchId);
    if (isClosed) {
      return false;
    }
    final failure = result.fold<Failure?>((value) => value, (_) => null);
    if (failure != null) {
      final code = failureCode(failure);
      emit(state.copyWith(isSubmitting: false, actionFailureCode: code));
      if (code == BackendErrorCode.requestClosed ||
          code == BackendErrorCode.notAllowed ||
          code == BackendErrorCode.matchNotFound) {
        await refresh();
      }
      return false;
    }

    emit(
      state.copyWith(
        request: request.copyWith(
          matchStatus: MatchStatus.declined,
          respondedAt: DateTime.now(),
        ),
        isSubmitting: false,
        actionFailureCode: null,
        acceptedSuccessfully: false,
        withdrawnSuccessfully: true,
        now: DateTime.now(),
      ),
    );
    _stopPolling();
    return true;
  }

  Future<bool> openDirections() async {
    final request = state.request;
    if (request == null) {
      return false;
    }
    final result = await _openDirections(
      OpenDirectionsParams(
        latitude: request.latitude,
        longitude: request.longitude,
        label: request.hospitalName,
      ),
    );
    return !isClosed && result.isRight();
  }

  void clearActionFailure() {
    if (state.actionFailureCode != null &&
        state.actionFailureCode != BackendErrorCode.requestClosed &&
        !isClosed) {
      emit(state.copyWith(actionFailureCode: null));
    }
  }

  Future<void> _fetch({required bool showLoading}) async {
    final matchId = _matchId;
    if (matchId == null || matchId.isEmpty || _isFetching) {
      return;
    }
    _isFetching = true;
    final generation = ++_loadGeneration;
    if (showLoading) {
      emit(
        IncomingDetailState(
          status: IncomingDetailStatus.loading,
          now: DateTime.now(),
        ),
      );
    } else if (state.request != null) {
      emit(state.copyWith(isRefreshing: true));
    }
    try {
      final result = await _getIncomingRequest(matchId);
      if (isClosed || generation != _loadGeneration) {
        return;
      }
      final failure = result.fold<Failure?>((value) => value, (_) => null);
      if (failure != null) {
        _onLoadFailure(failure, showLoading: showLoading);
        return;
      }
      final incoming = result.fold<IncomingRequest?>(
        (_) => null,
        (value) => value,
      );
      if (incoming == null) {
        _onLoadFailure(
          const ServerFailure(
            code: BackendErrorCode.matchNotFound,
            message: 'Match not found',
          ),
          showLoading: showLoading,
        );
        return;
      }
      emit(
        state.copyWith(
          status: IncomingDetailStatus.ready,
          request: incoming,
          failureCode: null,
          isRefreshing: false,
          isOffline: false,
          now: DateTime.now(),
        ),
      );
      _startPollingIfNeeded();
    } finally {
      _isFetching = false;
    }
  }

  void _onLoadFailure(Failure failure, {required bool showLoading}) {
    final code = failureCode(failure);
    if (code == BackendErrorCode.matchNotFound ||
        code == BackendErrorCode.requestNotFound) {
      _stopPolling();
      emit(
        state.copyWith(
          status: IncomingDetailStatus.notFound,
          request: null,
          failureCode: null,
          isRefreshing: false,
          isOffline: false,
        ),
      );
      return;
    }
    final offline = failure is NetworkFailure;
    if (!showLoading && state.request != null) {
      emit(
        state.copyWith(
          isRefreshing: false,
          isOffline: offline,
          failureCode: failureCode(failure),
        ),
      );
      return;
    }
    _stopPolling();
    emit(
      IncomingDetailState(
        status: offline
            ? IncomingDetailStatus.offline
            : IncomingDetailStatus.failure,
        failureCode: failureCode(failure),
        isOffline: offline,
      ),
    );
  }

  void _startPollingIfNeeded() {
    final request = state.request;
    if (request == null) {
      return;
    }
    if (request.isRequestClosed ||
        request.matchStatus == MatchStatus.declined ||
        request.matchStatus == MatchStatus.donated) {
      _stopPolling();
      return;
    }
    if (!_isVisible || _pollTimer != null) {
      return;
    }
    _pollTimer = Timer.periodic(IncomingConstants.pollInterval, (_) {
      unawaited(refresh());
    });
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  @override
  Future<void> close() async {
    _loadGeneration++;
    _stopPolling();
    return super.close();
  }
}
