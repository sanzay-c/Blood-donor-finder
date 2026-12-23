import 'dart:async';

import 'package:blood_donor_finder/core/error/failure_code.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/events/request_refresh_signal.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_summary.dart';
import 'package:blood_donor_finder/features/history/domain/usecases/get_donation_summary.dart';
import 'package:blood_donor_finder/features/home/domain/entities/eligibility.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/calculate_eligibility.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/get_donation_gap_days.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/get_my_donor_profile.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

enum HistoryOverviewStatus { initial, loading, ready, failure, offline }

class HistoryOverviewState extends Equatable {
  const HistoryOverviewState({
    this.status = HistoryOverviewStatus.initial,
    this.summary,
    this.isDonor = false,
    this.lastDonationDate,
    this.eligibility,
    this.isRefreshing = false,
    this.failureCode,
    this.refreshFailureCode,
  });

  final HistoryOverviewStatus status;
  final DonationSummary? summary;
  final bool isDonor;
  final DateTime? lastDonationDate;
  final Eligibility? eligibility;
  final bool isRefreshing;
  final String? failureCode;
  final String? refreshFailureCode;

  HistoryOverviewState copyWith({
    HistoryOverviewStatus? status,
    DonationSummary? summary,
    bool? isDonor,
    Object? lastDonationDate = _unset,
    Object? eligibility = _unset,
    bool? isRefreshing,
    Object? failureCode = _unset,
    Object? refreshFailureCode = _unset,
  }) {
    return HistoryOverviewState(
      status: status ?? this.status,
      summary: summary ?? this.summary,
      isDonor: isDonor ?? this.isDonor,
      lastDonationDate: identical(lastDonationDate, _unset)
          ? this.lastDonationDate
          : lastDonationDate as DateTime?,
      eligibility: identical(eligibility, _unset)
          ? this.eligibility
          : eligibility as Eligibility?,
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
    summary,
    isDonor,
    lastDonationDate,
    eligibility,
    isRefreshing,
    failureCode,
    refreshFailureCode,
  ];
}

const Object _unset = Object();

typedef _OverviewData = ({
  DonationSummary summary,
  bool isDonor,
  DateTime? lastDonationDate,
  Eligibility eligibility,
});

@injectable
class HistoryOverviewCubit extends Cubit<HistoryOverviewState> {
  HistoryOverviewCubit(
    this._getDonationSummary,
    this._getMyDonorProfile,
    this._getDonationGapDays,
    this._calculateEligibility,
    this._refreshSignal,
  ) : super(const HistoryOverviewState()) {
    _refreshSubscription = _refreshSignal.stream.listen((_) {
      if (!isClosed && state.status != HistoryOverviewStatus.initial) {
        unawaited(refresh());
      }
    });
  }

  final GetDonationSummary _getDonationSummary;
  final GetMyDonorProfile _getMyDonorProfile;
  final GetDonationGapDays _getDonationGapDays;
  final CalculateEligibility _calculateEligibility;
  final RequestRefreshSignal _refreshSignal;

  StreamSubscription<void>? _refreshSubscription;
  int _generation = 0;

  Future<void> load() async {
    final generation = ++_generation;
    emit(const HistoryOverviewState(status: HistoryOverviewStatus.loading));
    final result = await _fetch();
    if (isClosed || generation != _generation) {
      return;
    }
    result.fold(
      (failure) => emit(
        HistoryOverviewState(
          status: failure is NetworkFailure
              ? HistoryOverviewStatus.offline
              : HistoryOverviewStatus.failure,
          failureCode: failureCode(failure),
        ),
      ),
      (data) => emit(_readyState(data)),
    );
  }

  Future<void> refresh() async {
    if (state.status == HistoryOverviewStatus.initial ||
        state.status == HistoryOverviewStatus.loading ||
        state.summary == null) {
      await load();
      return;
    }
    if (state.isRefreshing) {
      return;
    }
    final generation = ++_generation;
    emit(state.copyWith(isRefreshing: true, refreshFailureCode: null));
    final result = await _fetch();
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
      (data) => emit(_readyState(data)),
    );
  }

  HistoryOverviewState _readyState(_OverviewData data) {
    return HistoryOverviewState(
      status: HistoryOverviewStatus.ready,
      summary: data.summary,
      isDonor: data.isDonor,
      lastDonationDate: data.lastDonationDate,
      eligibility: data.eligibility,
    );
  }

  Future<Either<Failure, _OverviewData>> _fetch() async {
    final summaryResult = await _getDonationSummary(const NoParams());
    Failure? failure;
    final summary = summaryResult.fold<DonationSummary?>((value) {
      failure = value;
      return null;
    }, (value) => value);
    if (failure != null || summary == null) {
      return Left(failure!);
    }

    failure = null;
    final profileResult = await _getMyDonorProfile(const NoParams());
    final profile = profileResult.fold<DonorProfile?>((value) {
      failure = value;
      return null;
    }, (value) => value);
    if (failure != null) {
      return Left(failure!);
    }

    failure = null;
    final gapResult = await _getDonationGapDays(const NoParams());
    final gapDays = gapResult.fold<int?>((value) {
      failure = value;
      return null;
    }, (value) => value);
    if (failure != null || gapDays == null) {
      return Left(failure!);
    }

    failure = null;
    final lastDonationDate = profile?.lastDonationDate;
    final eligibilityResult = await _calculateEligibility(
      CalculateEligibilityParams(
        lastDonationDate: lastDonationDate,
        donationGapDays: gapDays,
        today: DateTime.now(),
      ),
    );
    final eligibility = eligibilityResult.fold<Eligibility?>((value) {
      failure = value;
      return null;
    }, (value) => value);
    if (failure != null || eligibility == null) {
      return Left(failure!);
    }

    return Right((
      summary: summary,
      isDonor: profile != null,
      lastDonationDate: lastDonationDate,
      eligibility: eligibility,
    ));
  }

  @override
  Future<void> close() async {
    _generation++;
    await _refreshSubscription?.cancel();
    _refreshSubscription = null;
    return super.close();
  }
}
