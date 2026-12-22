import 'dart:async';

import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/events/request_refresh_signal.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/home/domain/entities/eligibility.dart';
import 'package:blood_donor_finder/features/home/domain/entities/my_open_request.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/calculate_eligibility.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/get_donation_gap_days.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/get_my_display_name.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/get_my_open_requests.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Load status for independent Home sections.
enum HomeSectionStatus { initial, loading, success, empty, failure, offline }

class HomeState extends Equatable {
  const HomeState({
    this.greetingStatus = HomeSectionStatus.initial,
    this.displayName = '',
    this.greetingFailure,
    this.myRequestsStatus = HomeSectionStatus.initial,
    this.myRequests = const [],
    this.myRequestsFailure,
    this.eligibilityStatus = HomeSectionStatus.initial,
    this.eligibility,
    this.eligibilityFailure,
  });

  final HomeSectionStatus greetingStatus;
  final String displayName;
  final Failure? greetingFailure;

  final HomeSectionStatus myRequestsStatus;
  final List<MyOpenRequest> myRequests;
  final Failure? myRequestsFailure;

  final HomeSectionStatus eligibilityStatus;
  final Eligibility? eligibility;
  final Failure? eligibilityFailure;

  /// First token of the profile name, or empty when unavailable.
  String get firstName {
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    return parts.isEmpty ? '' : parts.first;
  }

  HomeState copyWith({
    HomeSectionStatus? greetingStatus,
    String? displayName,
    Object? greetingFailure = _unset,
    HomeSectionStatus? myRequestsStatus,
    List<MyOpenRequest>? myRequests,
    Object? myRequestsFailure = _unset,
    HomeSectionStatus? eligibilityStatus,
    Object? eligibility = _unset,
    Object? eligibilityFailure = _unset,
  }) {
    return HomeState(
      greetingStatus: greetingStatus ?? this.greetingStatus,
      displayName: displayName ?? this.displayName,
      greetingFailure: identical(greetingFailure, _unset)
          ? this.greetingFailure
          : greetingFailure as Failure?,
      myRequestsStatus: myRequestsStatus ?? this.myRequestsStatus,
      myRequests: myRequests ?? this.myRequests,
      myRequestsFailure: identical(myRequestsFailure, _unset)
          ? this.myRequestsFailure
          : myRequestsFailure as Failure?,
      eligibilityStatus: eligibilityStatus ?? this.eligibilityStatus,
      eligibility: identical(eligibility, _unset)
          ? this.eligibility
          : eligibility as Eligibility?,
      eligibilityFailure: identical(eligibilityFailure, _unset)
          ? this.eligibilityFailure
          : eligibilityFailure as Failure?,
    );
  }

  @override
  List<Object?> get props => [
    greetingStatus,
    displayName,
    greetingFailure,
    myRequestsStatus,
    myRequests,
    myRequestsFailure,
    eligibilityStatus,
    eligibility,
    eligibilityFailure,
  ];
}

const Object _unset = Object();

/// Loads the greeting name, own open requests, donation gap and eligibility.
@injectable
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(
    this._getMyDisplayName,
    this._getMyOpenRequests,
    this._getDonationGapDays,
    this._calculateEligibility,
    this._refreshSignal,
  ) : super(const HomeState()) {
    _refreshSubscription = _refreshSignal.stream.listen((_) {
      if (!isClosed) {
        loadMyRequests();
      }
    });
  }

  final GetMyDisplayName _getMyDisplayName;
  final GetMyOpenRequests _getMyOpenRequests;
  final GetDonationGapDays _getDonationGapDays;
  final CalculateEligibility _calculateEligibility;
  final RequestRefreshSignal _refreshSignal;

  StreamSubscription<void>? _refreshSubscription;

  bool _profileSet = false;
  DonorProfile? _donorProfile;
  int? _gapDays;
  Failure? _gapFailure;
  bool _eligibilityComputed = false;
  DateTime? _computedLastDonation;
  int _eligibilitySequence = 0;

  /// Loads all Home sections independently.
  Future<void> load() async {
    await Future.wait([
      loadGreeting(),
      loadMyRequests(),
      _loadGapDays(),
    ]);
  }

  Future<void> loadGreeting() async {
    emit(
      state.copyWith(
        greetingStatus: HomeSectionStatus.loading,
        greetingFailure: null,
      ),
    );
    final result = await _getMyDisplayName(const NoParams());
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          greetingStatus: HomeSectionStatus.failure,
          displayName: '',
          greetingFailure: failure,
        ),
      ),
      (name) => emit(
        state.copyWith(
          greetingStatus: HomeSectionStatus.success,
          displayName: name.trim(),
          greetingFailure: null,
        ),
      ),
    );
  }

  Future<void> loadMyRequests() async {
    emit(
      state.copyWith(
        myRequestsStatus: HomeSectionStatus.loading,
        myRequestsFailure: null,
      ),
    );
    final result = await _getMyOpenRequests(const NoParams());
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          myRequestsStatus: _statusFor(failure),
          myRequests: const [],
          myRequestsFailure: failure,
        ),
      ),
      (requests) => emit(
        state.copyWith(
          myRequestsStatus: requests.isEmpty
              ? HomeSectionStatus.empty
              : HomeSectionStatus.success,
          myRequests: requests,
          myRequestsFailure: null,
        ),
      ),
    );
  }

  Future<void> _loadGapDays() async {
    _gapDays = null;
    _gapFailure = null;
    _eligibilityComputed = false;
    emit(
      state.copyWith(
        eligibilityStatus: HomeSectionStatus.loading,
        eligibilityFailure: null,
      ),
    );
    final result = await _getDonationGapDays(const NoParams());
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) {
        _gapFailure = failure;
        if (_profileSet && _donorProfile != null) {
          emit(
            state.copyWith(
              eligibilityStatus: _statusFor(failure),
              eligibility: null,
              eligibilityFailure: failure,
            ),
          );
        }
      },
      (days) {
        _gapDays = days;
        _gapFailure = null;
      },
    );
    await _recalculateEligibility();
  }

  /// Called after the shared DonorProfileCubit loads a profile (or null).
  void setDonorProfile(DonorProfile? profile) {
    _profileSet = true;
    _donorProfile = profile;
    if (profile == null) {
      _eligibilitySequence++;
      _eligibilityComputed = false;
      emit(
        state.copyWith(
          eligibilityStatus: HomeSectionStatus.empty,
          eligibility: null,
          eligibilityFailure: null,
        ),
      );
      return;
    }
    if (_eligibilityComputed &&
        _computedLastDonation == profile.lastDonationDate &&
        _gapFailure == null &&
        _gapDays != null) {
      return;
    }
    _eligibilityComputed = false;
    _recalculateEligibility();
  }

  Future<void> _recalculateEligibility() async {
    if (!_profileSet) {
      return;
    }
    final profile = _donorProfile;
    if (profile == null) {
      return;
    }
    if (_gapFailure != null) {
      emit(
        state.copyWith(
          eligibilityStatus: _statusFor(_gapFailure!),
          eligibility: null,
          eligibilityFailure: _gapFailure,
        ),
      );
      return;
    }
    final gapDays = _gapDays;
    if (gapDays == null) {
      emit(
        state.copyWith(
          eligibilityStatus: HomeSectionStatus.loading,
          eligibilityFailure: null,
        ),
      );
      return;
    }

    final sequence = ++_eligibilitySequence;
    if (state.eligibility == null) {
      emit(
        state.copyWith(
          eligibilityStatus: HomeSectionStatus.loading,
          eligibilityFailure: null,
        ),
      );
    }
    final result = await _calculateEligibility(
      CalculateEligibilityParams(
        lastDonationDate: profile.lastDonationDate,
        donationGapDays: gapDays,
      ),
    );
    if (isClosed || sequence != _eligibilitySequence) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          eligibilityStatus: _statusFor(failure),
          eligibilityFailure: failure,
        ),
      ),
      (eligibility) {
        _eligibilityComputed = true;
        _computedLastDonation = profile.lastDonationDate;
        emit(
          state.copyWith(
            eligibilityStatus: HomeSectionStatus.success,
            eligibility: eligibility,
            eligibilityFailure: null,
          ),
        );
      },
    );
  }

  /// Retries eligibility by reloading the configured donation gap.
  Future<void> retryEligibility() async {
    _eligibilityComputed = false;
    await _loadGapDays();
  }

  HomeSectionStatus _statusFor(Failure failure) {
    return failure is NetworkFailure
        ? HomeSectionStatus.offline
        : HomeSectionStatus.failure;
  }

  @override
  Future<void> close() async {
    await _refreshSubscription?.cancel();
    _refreshSubscription = null;
    return super.close();
  }
}
