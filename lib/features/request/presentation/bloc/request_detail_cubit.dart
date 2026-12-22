import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/events/request_refresh_signal.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/search_progress.dart';
import 'package:blood_donor_finder/features/matching/domain/usecases/close_request.dart';
import 'package:blood_donor_finder/features/matching/domain/usecases/watch_search_progress.dart';
import 'package:blood_donor_finder/features/request/domain/constants/request_constants.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_detail.dart';
import 'package:blood_donor_finder/features/request/domain/entities/timeline_step.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/build_timeline.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/get_request_detail.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/open_directions.dart';
import 'package:blood_donor_finder/features/request/presentation/bloc/request_failure_code.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

enum RequestDetailStatus { loading, ready, notFound, failure, offline }

class RequestDetailState extends Equatable {
  const RequestDetailState({
    this.status = RequestDetailStatus.loading,
    this.detail,
    this.timeline = const [],
    this.failureCode,
    this.isRefreshing = false,
    this.refreshFailureCode,
    this.isOffline = false,
    this.searchProgress,
    this.liveFailureCode,
    this.isClosing = false,
    this.closeFailureCode,
    this.now,
  });

  final RequestDetailStatus status;
  final RequestDetail? detail;
  final List<TimelineStep> timeline;
  final String? failureCode;
  final bool isRefreshing;
  final String? refreshFailureCode;
  final bool isOffline;
  final SearchProgress? searchProgress;
  final String? liveFailureCode;
  final bool isClosing;
  final String? closeFailureCode;
  final DateTime? now;

  bool get hasData => detail != null;

  bool get canClose =>
      detail?.isOpen == true && !isClosing && !isRefreshing;

  RequestDetailState copyWith({
    RequestDetailStatus? status,
    Object? detail = _unset,
    List<TimelineStep>? timeline,
    Object? failureCode = _unset,
    bool? isRefreshing,
    Object? refreshFailureCode = _unset,
    bool? isOffline,
    Object? searchProgress = _unset,
    Object? liveFailureCode = _unset,
    bool? isClosing,
    Object? closeFailureCode = _unset,
    Object? now = _unset,
  }) {
    return RequestDetailState(
      status: status ?? this.status,
      detail: identical(detail, _unset) ? this.detail : detail as RequestDetail?,
      timeline: timeline ?? this.timeline,
      failureCode: identical(failureCode, _unset)
          ? this.failureCode
          : failureCode as String?,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      refreshFailureCode: identical(refreshFailureCode, _unset)
          ? this.refreshFailureCode
          : refreshFailureCode as String?,
      isOffline: isOffline ?? this.isOffline,
      searchProgress: identical(searchProgress, _unset)
          ? this.searchProgress
          : searchProgress as SearchProgress?,
      liveFailureCode: identical(liveFailureCode, _unset)
          ? this.liveFailureCode
          : liveFailureCode as String?,
      isClosing: isClosing ?? this.isClosing,
      closeFailureCode: identical(closeFailureCode, _unset)
          ? this.closeFailureCode
          : closeFailureCode as String?,
      now: identical(now, _unset) ? this.now : now as DateTime?,
    );
  }

  @override
  List<Object?> get props => [
    status,
    detail,
    timeline,
    failureCode,
    isRefreshing,
    refreshFailureCode,
    isOffline,
    searchProgress,
    liveFailureCode,
    isClosing,
    closeFailureCode,
    now,
  ];
}

const Object _unset = Object();

/// Owns request detail loading, live progress, timeline and close actions.
@injectable
class RequestDetailCubit extends Cubit<RequestDetailState> {
  RequestDetailCubit(
    this._getRequestDetail,
    this._watchSearchProgress,
    this._closeRequest,
    this._buildTimeline,
    this._openDirections,
    this._refreshSignal,
  ) : super(const RequestDetailState());

  final GetRequestDetail _getRequestDetail;
  final WatchSearchProgress _watchSearchProgress;
  final CloseRequest _closeRequest;
  final BuildTimeline _buildTimeline;
  final OpenDirections _openDirections;
  final RequestRefreshSignal _refreshSignal;

  String? _requestId;
  int _loadGeneration = 0;
  int _liveGeneration = 0;
  StreamSubscription<Either<Failure, SearchProgress>>? _liveSubscription;
  Timer? _ticker;
  bool _isRefetching = false;
  bool _refetchPending = false;
  RequestStatus? _lastLiveStatus;
  int? _lastNotified;
  int? _lastAccepted;
  int? _lastDonated;

  Future<void> load(String requestId) async {
    final id = requestId.trim();
    _requestId = id;
    _loadGeneration++;
    _lastLiveStatus = null;
    _lastNotified = null;
    _lastAccepted = null;
    _lastDonated = null;
    await _stopLive();
    _stopTicker();
    if (id.isEmpty) {
      emit(
        const RequestDetailState(status: RequestDetailStatus.notFound),
      );
      return;
    }
    emit(
      RequestDetailState(
        status: RequestDetailStatus.loading,
        now: DateTime.now(),
      ),
    );
    await _loadDetail(full: true);
  }

  Future<void> retry() => load(_requestId ?? '');

  Future<void> refresh() async {
    final id = _requestId;
    if (id == null || id.isEmpty) {
      return;
    }
    if (state.detail == null || state.status != RequestDetailStatus.ready) {
      await load(id);
      return;
    }
    if (state.isRefreshing) {
      return;
    }
    emit(state.copyWith(isRefreshing: true, refreshFailureCode: null));
    await _loadDetail(full: false);
  }

  Future<void> _loadDetail({required bool full}) async {
    final id = _requestId;
    if (id == null || id.isEmpty) {
      return;
    }
    final generation = ++_loadGeneration;
    final result = await _getRequestDetail(id);
    if (isClosed || generation != _loadGeneration) {
      return;
    }
    result.fold(
      (failure) => _onDetailFailure(failure, full: full),
      _onDetailLoaded,
    );
  }

  void _onDetailLoaded(RequestDetail detail) {
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        status: RequestDetailStatus.ready,
        detail: detail,
        timeline: _buildTimeline(detail),
        failureCode: null,
        isRefreshing: false,
        refreshFailureCode: null,
        isOffline: false,
        now: DateTime.now(),
      ),
    );
    _startTicker();
    if (detail.isOpen) {
      _ensureLive();
    } else {
      unawaited(_stopLive());
      emit(
        state.copyWith(
          searchProgress: null,
          liveFailureCode: null,
          closeFailureCode: null,
        ),
      );
    }
  }

  void _onDetailFailure(Failure failure, {required bool full}) {
    if (isClosed) {
      return;
    }
    final code = requestFailureCode(failure);
    if (code == BackendErrorCode.requestNotFound) {
      unawaited(_stopLive());
      _stopTicker();
      emit(
        state.copyWith(
          status: RequestDetailStatus.notFound,
          detail: null,
          timeline: const [],
          failureCode: null,
          isRefreshing: false,
          refreshFailureCode: null,
          isOffline: false,
          searchProgress: null,
          liveFailureCode: null,
          isClosing: false,
        ),
      );
      return;
    }
    final isOffline = failure is NetworkFailure;
    if (!full && state.detail != null) {
      emit(
        state.copyWith(
          isRefreshing: false,
          refreshFailureCode: code,
          isOffline: isOffline,
        ),
      );
      return;
    }
    unawaited(_stopLive());
    _stopTicker();
    emit(
      state.copyWith(
        status: isOffline
            ? RequestDetailStatus.offline
            : RequestDetailStatus.failure,
        detail: null,
        timeline: const [],
        failureCode: code,
        isRefreshing: false,
        refreshFailureCode: null,
        isOffline: isOffline,
        searchProgress: null,
        liveFailureCode: null,
        isClosing: false,
      ),
    );
  }

  void _ensureLive() {
    final id = _requestId;
    final detail = state.detail;
    if (id == null || detail == null || !detail.isOpen) {
      return;
    }
    if (_liveSubscription != null) {
      return;
    }
    _lastLiveStatus = detail.status;
    _lastNotified = detail.notifiedCount;
    _lastAccepted = detail.acceptedCount;
    _lastDonated = detail.donatedCount;
    final generation = ++_liveGeneration;
    _liveSubscription = _watchSearchProgress(id).listen(
      (event) {
        if (isClosed || generation != _liveGeneration) {
          return;
        }
        _onLiveEvent(event);
      },
      onError: (Object error, StackTrace stackTrace) {
        if (isClosed || generation != _liveGeneration) {
          return;
        }
        _onLiveFailure(UnknownFailure(error.toString()));
      },
      onDone: () {
        if (generation == _liveGeneration) {
          _liveSubscription = null;
        }
      },
    );
  }

  Future<void> _stopLive() async {
    _liveGeneration++;
    final subscription = _liveSubscription;
    _liveSubscription = null;
    await subscription?.cancel();
  }

  void _onLiveEvent(Either<Failure, SearchProgress> event) {
    event.fold(_onLiveFailure, (progress) {
      if (isClosed) {
        return;
      }
      final changed =
          progress.status != _lastLiveStatus ||
          progress.notifiedCount != _lastNotified ||
          progress.acceptedCount != _lastAccepted ||
          progress.donatedCount != _lastDonated;
      _lastLiveStatus = progress.status;
      _lastNotified = progress.notifiedCount;
      _lastAccepted = progress.acceptedCount;
      _lastDonated = progress.donatedCount;
      emit(
        state.copyWith(
          searchProgress: progress,
          liveFailureCode: null,
          isOffline: false,
        ),
      );
      if (changed) {
        unawaited(_refetchDetail());
      }
    });
  }

  void _onLiveFailure(Failure failure) {
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        liveFailureCode: requestFailureCode(failure),
        isOffline: failure is NetworkFailure,
      ),
    );
  }

  Future<void> _refetchDetail() async {
    if (_isRefetching) {
      _refetchPending = true;
      return;
    }
    _isRefetching = true;
    try {
      do {
        _refetchPending = false;
        await _loadDetail(full: false);
      } while (_refetchPending && !isClosed);
    } finally {
      _isRefetching = false;
    }
  }

  Future<bool> markCompleted() => _close(RequestStatus.fulfilled);

  Future<bool> cancelRequest() => _close(RequestStatus.cancelled);

  Future<bool> _close(RequestStatus status) async {
    final id = _requestId;
    final detail = state.detail;
    if (id == null || detail == null || !detail.isOpen || state.isClosing) {
      return false;
    }
    emit(state.copyWith(isClosing: true, closeFailureCode: null));
    final result = await _closeRequest(id, status: status);
    if (isClosed) {
      return false;
    }
    return result.fold(
      (failure) {
        final code = requestFailureCode(failure);
        emit(state.copyWith(isClosing: false, closeFailureCode: code));
        if (code == BackendErrorCode.requestClosed ||
            code == BackendErrorCode.invalidStatus ||
            code == BackendErrorCode.notAllowed ||
            code == BackendErrorCode.requestNotFound) {
          _refreshSignal.notify();
          unawaited(_refetchDetail());
        }
        return false;
      },
      (_) {
        final closedAt = DateTime.now();
        final updated = detail.copyWith(status: status, closedAt: closedAt);
        emit(
          state.copyWith(
            detail: updated,
            timeline: _buildTimeline(updated),
            isClosing: false,
            closeFailureCode: null,
            searchProgress: null,
            liveFailureCode: null,
            isOffline: false,
            now: closedAt,
          ),
        );
        unawaited(_stopLive());
        _refreshSignal.notify();
        unawaited(_refetchDetail());
        return true;
      },
    );
  }

  Future<bool> openDirections() async {
    final detail = state.detail;
    if (detail == null) {
      return false;
    }
    final result = await _openDirections(
      OpenDirectionsParams(
        latitude: detail.latitude,
        longitude: detail.longitude,
        label: detail.hospitalName,
      ),
    );
    if (isClosed) {
      return false;
    }
    return result.isRight();
  }

  void clearCloseFailure() {
    if (state.closeFailureCode != null && !isClosed) {
      emit(state.copyWith(closeFailureCode: null));
    }
  }

  void clearRefreshFailure() {
    if (state.refreshFailureCode != null && !isClosed) {
      emit(state.copyWith(refreshFailureCode: null));
    }
  }

  void _startTicker() {
    if (_ticker?.isActive ?? false) {
      return;
    }
    _ticker = Timer.periodic(RequestConstants.detailTickerInterval, (_) {
      if (!isClosed && state.status == RequestDetailStatus.ready) {
        emit(state.copyWith(now: DateTime.now()));
      }
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  Future<void> close() async {
    _loadGeneration++;
    _stopTicker();
    await _stopLive();
    return super.close();
  }
}
