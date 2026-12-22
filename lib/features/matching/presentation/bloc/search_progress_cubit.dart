import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/matching/domain/constants/matching_constants.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/search_progress.dart';
import 'package:blood_donor_finder/features/matching/domain/usecases/close_request.dart';
import 'package:blood_donor_finder/features/matching/domain/usecases/watch_search_progress.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

const Object _unset = Object();

enum SearchProgressStatus { loading, ready, notFound, failure }

class SearchProgressState extends Equatable {
  const SearchProgressState({
    this.status = SearchProgressStatus.loading,
    this.progress,
    this.isOffline = false,
    this.lastUpdatedAt,
    this.failureCode,
    this.refreshFailureCode,
    this.isCancelling = false,
    this.cancelFailureCode,
    this.now,
  });

  final SearchProgressStatus status;
  final SearchProgress? progress;
  final bool isOffline;
  final DateTime? lastUpdatedAt;
  final String? failureCode;
  final String? refreshFailureCode;
  final bool isCancelling;
  final String? cancelFailureCode;
  final DateTime? now;

  bool get hasData => progress != null;

  bool get isTerminal => progress?.isTerminal ?? false;

  SearchProgressState copyWith({
    SearchProgressStatus? status,
    Object? progress = _unset,
    bool? isOffline,
    Object? lastUpdatedAt = _unset,
    Object? failureCode = _unset,
    Object? refreshFailureCode = _unset,
    bool? isCancelling,
    Object? cancelFailureCode = _unset,
    Object? now = _unset,
  }) {
    return SearchProgressState(
      status: status ?? this.status,
      progress: identical(progress, _unset)
          ? this.progress
          : progress as SearchProgress?,
      isOffline: isOffline ?? this.isOffline,
      lastUpdatedAt: identical(lastUpdatedAt, _unset)
          ? this.lastUpdatedAt
          : lastUpdatedAt as DateTime?,
      failureCode: identical(failureCode, _unset)
          ? this.failureCode
          : failureCode as String?,
      refreshFailureCode: identical(refreshFailureCode, _unset)
          ? this.refreshFailureCode
          : refreshFailureCode as String?,
      isCancelling: isCancelling ?? this.isCancelling,
      cancelFailureCode: identical(cancelFailureCode, _unset)
          ? this.cancelFailureCode
          : cancelFailureCode as String?,
      now: identical(now, _unset) ? this.now : now as DateTime?,
    );
  }

  @override
  List<Object?> get props => [
    status,
    progress,
    isOffline,
    lastUpdatedAt,
    failureCode,
    refreshFailureCode,
    isCancelling,
    cancelFailureCode,
    now,
  ];
}

@injectable
class SearchProgressCubit extends Cubit<SearchProgressState>
    with WidgetsBindingObserver {
  SearchProgressCubit(this._watchSearchProgress, this._closeRequest)
    : super(const SearchProgressState()) {
    WidgetsBinding.instance.addObserver(this);
  }

  final WatchSearchProgress _watchSearchProgress;
  final CloseRequest _closeRequest;

  StreamSubscription<Either<Failure, SearchProgress>>? _subscription;
  Timer? _tickTimer;
  String? _requestId;
  bool _started = false;
  bool _paused = false;
  bool _stoppedForTerminal = false;

  void start(String requestId) {
    final id = requestId.trim();
    if (_started || isClosed) {
      return;
    }
    _started = true;
    if (id.isEmpty) {
      _stoppedForTerminal = true;
      emit(
        state.copyWith(
          status: SearchProgressStatus.notFound,
          failureCode: null,
          refreshFailureCode: null,
        ),
      );
      return;
    }
    _requestId = id;
    _paused = false;
    _stoppedForTerminal = false;
    _subscribe();
    _startTicking();
  }

  Future<void> retry() async {
    final id = _requestId;
    if (id == null || isClosed || state.isTerminal) {
      return;
    }
    _paused = false;
    _stoppedForTerminal = false;
    if (!state.hasData) {
      emit(
        state.copyWith(
          status: SearchProgressStatus.loading,
          failureCode: null,
          refreshFailureCode: null,
          isOffline: false,
        ),
      );
    }
    await _cancelSubscription();
    if (isClosed) {
      return;
    }
    _subscribe();
    if (!_isTicking) {
      _startTicking();
    }
  }

  Future<void> cancelRequest() async {
    final id = _requestId;
    final current = state.progress;
    if (id == null ||
        current == null ||
        !current.isOpen ||
        state.isCancelling ||
        isClosed) {
      return;
    }

    emit(state.copyWith(isCancelling: true, cancelFailureCode: null));
    final result = await _closeRequest(id);
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) {
        emit(
          state.copyWith(
            isCancelling: false,
            cancelFailureCode: _failureCode(failure),
          ),
        );
      },
      (_) {
        final latest = state.progress;
        if (latest != null) {
          emit(
            state.copyWith(
              progress: latest.copyWith(status: RequestStatus.cancelled),
              isCancelling: false,
              cancelFailureCode: null,
              now: DateTime.now(),
            ),
          );
        }
        _stoppedForTerminal = true;
        _stopUpdates();
      },
    );
  }

  void clearCancelFailure() {
    if (state.cancelFailureCode != null && !isClosed) {
      emit(state.copyWith(cancelFailureCode: null));
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (isClosed || !_started || this.state.isTerminal) {
      return;
    }
    switch (state) {
      case AppLifecycleState.resumed:
        if (_paused && !_stoppedForTerminal) {
          _paused = false;
          _subscribe();
          if (!_isTicking) {
            _startTicking();
          }
        }
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _paused = true;
        _stopUpdates();
        break;
    }
  }

  void _subscribe() {
    final id = _requestId;
    if (id == null || isClosed || _stoppedForTerminal || _paused) {
      return;
    }
    _subscription = _watchSearchProgress(id).listen(
      _onEvent,
      onError: (Object error, StackTrace stackTrace) {
        _onFailure(UnknownFailure(error.toString()));
      },
    );
  }

  void _onEvent(Either<Failure, SearchProgress> event) {
    if (isClosed || _stoppedForTerminal) {
      return;
    }
    event.fold(_onFailure, _onProgress);
  }

  void _onProgress(SearchProgress progress) {
    if (isClosed) {
      return;
    }
    final now = DateTime.now();
    emit(
      state.copyWith(
        status: SearchProgressStatus.ready,
        progress: progress,
        isOffline: false,
        lastUpdatedAt: now,
        failureCode: null,
        refreshFailureCode: null,
        now: now,
      ),
    );
    if (progress.isTerminal) {
      _stoppedForTerminal = true;
      _stopUpdates();
    }
  }

  void _onFailure(Failure failure) {
    if (isClosed) {
      return;
    }
    final code = _failureCode(failure);
    final now = DateTime.now();
    if (state.hasData) {
      emit(
        state.copyWith(
          isOffline: failure is NetworkFailure,
          refreshFailureCode: code,
          now: now,
        ),
      );
      return;
    }

    final notFound = code == BackendErrorCode.requestNotFound;
    emit(
      state.copyWith(
        status: notFound
            ? SearchProgressStatus.notFound
            : SearchProgressStatus.failure,
        isOffline: failure is NetworkFailure,
        failureCode: notFound ? null : code,
        now: now,
      ),
    );
  }

  String _failureCode(Failure failure) {
    return switch (failure) {
      NetworkFailure() => BackendErrorCode.networkError,
      AuthFailure(:final code) => code ?? BackendErrorCode.notAuthenticated,
      ValidationFailure(:final code) => code ?? 'validation_error',
      ServerFailure(:final code) => code,
      LocationFailure() => failure.code,
      UnknownFailure() => 'server_error',
    };
  }

  bool get _isTicking => _tickTimer?.isActive ?? false;

  void _startTicking() {
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(MatchingConstants.countdownTick, (_) {
      if (!isClosed && !_paused && !_stoppedForTerminal) {
        emit(state.copyWith(now: DateTime.now()));
      }
    });
  }

  void _stopUpdates() {
    _tickTimer?.cancel();
    _tickTimer = null;
    unawaited(_cancelSubscription());
  }

  Future<void> _cancelSubscription() async {
    final subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();
  }

  @override
  Future<void> close() async {
    WidgetsBinding.instance.removeObserver(this);
    _tickTimer?.cancel();
    _tickTimer = null;
    await _cancelSubscription();
    return super.close();
  }
}
