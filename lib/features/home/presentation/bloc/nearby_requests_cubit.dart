import 'dart:async';

import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/home/domain/constants/home_constants.dart';
import 'package:blood_donor_finder/features/home/domain/entities/nearby_filter.dart';
import 'package:blood_donor_finder/features/home/domain/entities/nearby_request.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/get_nearby_requests.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/is_compatible.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/location_service.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/get_current_location.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/open_settings.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Where the coordinates used for the nearby query came from.
enum NearbyLocationSource { none, saved, device }

/// States for the Nearby Requests section.
enum NearbyRequestsStatus {
  initial,
  needsLocationExplanation,
  loading,
  success,
  empty,
  failure,
  offline,
  locationPermissionDenied,
  locationServicesDisabled,
  locationUnavailable,
}

class NearbyRequestsState extends Equatable {
  const NearbyRequestsState({
    this.status = NearbyRequestsStatus.initial,
    this.requests = const [],
    this.compatibleRequestIds = const {},
    this.filter = NearbyFilter.all,
    this.radiusKm = defaultNearbyRadiusKm,
    this.isDonor = false,
    this.isRefreshing = false,
    this.failure,
    this.locationSource = NearbyLocationSource.none,
  });

  final NearbyRequestsStatus status;
  final List<NearbyRequest> requests;

  /// Request ids the current donor can donate to, precomputed in the cubit.
  final Set<String> compatibleRequestIds;
  final NearbyFilter filter;
  final int radiusKm;
  final bool isDonor;
  final bool isRefreshing;
  final Failure? failure;
  final NearbyLocationSource locationSource;

  /// Requests after applying the active filter.
  List<NearbyRequest> get visibleRequests {
    return applyNearbyFilter(
      requests: requests,
      filter: filter,
      compatibleRequestIds: compatibleRequestIds,
    );
  }

  bool get hasLocation => locationSource != NearbyLocationSource.none;

  NearbyRequestsState copyWith({
    NearbyRequestsStatus? status,
    List<NearbyRequest>? requests,
    Set<String>? compatibleRequestIds,
    NearbyFilter? filter,
    int? radiusKm,
    bool? isDonor,
    bool? isRefreshing,
    Object? failure = _unset,
    NearbyLocationSource? locationSource,
  }) {
    return NearbyRequestsState(
      status: status ?? this.status,
      requests: requests ?? this.requests,
      compatibleRequestIds:
          compatibleRequestIds ?? this.compatibleRequestIds,
      filter: filter ?? this.filter,
      radiusKm: radiusKm ?? this.radiusKm,
      isDonor: isDonor ?? this.isDonor,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      failure: identical(failure, _unset) ? this.failure : failure as Failure?,
      locationSource: locationSource ?? this.locationSource,
    );
  }

  @override
  List<Object?> get props => [
    status,
    requests,
    compatibleRequestIds,
    filter,
    radiusKm,
    isDonor,
    isRefreshing,
    failure,
    locationSource,
  ];
}

const Object _unset = Object();

/// Loads nearby requests using saved donor coordinates or device location.
@injectable
class NearbyRequestsCubit extends Cubit<NearbyRequestsState> {
  NearbyRequestsCubit(
    this._getNearbyRequests,
    this._getCurrentLocation,
    this._openSettings,
    this._isCompatible, {
    @ignoreParam DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(const NearbyRequestsState());

  final GetNearbyRequests _getNearbyRequests;
  final GetCurrentLocation _getCurrentLocation;
  final OpenSettings _openSettings;
  final IsCompatible _isCompatible;
  final DateTime Function() _clock;

  DonorProfile? _donorProfile;
  GeoPoint? _location;
  GeoPoint? _lastSavedLocation;
  bool _didInitialLocationSetup = false;
  bool _preferDeviceLocation = false;
  bool _locationRequestInFlight = false;
  DateTime? _lastFetchAt;
  int _fetchSequence = 0;

  /// Called by Home whenever the shared DonorProfileCubit resolves.
  Future<void> setDonorProfile(DonorProfile? profile) async {
    _donorProfile = profile;
    final isDonor = profile != null;
    final saved = profile != null && profile.hasLocation
        ? GeoPoint(
            latitude: profile.latitude!,
            longitude: profile.longitude!,
          )
        : null;
    final savedChanged = saved != _lastSavedLocation;
    _lastSavedLocation = saved;

    if (saved != null) {
      _preferDeviceLocation = false;
      final shouldFetch =
          !_didInitialLocationSetup ||
          state.locationSource != NearbyLocationSource.saved ||
          savedChanged ||
          state.requests.isEmpty &&
              state.status == NearbyRequestsStatus.empty;
      _location = saved;
      _didInitialLocationSetup = true;
      if (shouldFetch) {
        await _fetchRequests(
          location: saved,
          source: NearbyLocationSource.saved,
          showLoading: true,
        );
      } else {
        _emitProfileUpdate(isDonor: isDonor);
        await _updateCompatibilityForCurrentRequests();
      }
      return;
    }

    if (!_didInitialLocationSetup ||
        state.locationSource == NearbyLocationSource.saved) {
      _didInitialLocationSetup = true;
      _preferDeviceLocation = false;
      _location = null;
      _fetchSequence++;
      emit(
        state.copyWith(
          status: NearbyRequestsStatus.needsLocationExplanation,
          requests: const [],
          compatibleRequestIds: const {},
          isDonor: isDonor,
          isRefreshing: false,
          failure: null,
          locationSource: NearbyLocationSource.none,
        ),
      );
      return;
    }

    if (state.locationSource == NearbyLocationSource.none ||
        state.status == NearbyRequestsStatus.needsLocationExplanation) {
      _emitProfileUpdate(isDonor: isDonor);
      return;
    }

    _emitProfileUpdate(isDonor: isDonor);
    await _updateCompatibilityForCurrentRequests();
  }

  void _emitProfileUpdate({required bool isDonor}) {
    emit(
      state.copyWith(
        isDonor: isDonor,
        filter: !isDonor && state.filter == NearbyFilter.canDonateTo
            ? NearbyFilter.all
            : null,
      ),
    );
  }

  /// Called when the shared donor profile itself failed to load.
  void handleProfileFailure(Failure failure) {
    if (_didInitialLocationSetup &&
        state.locationSource != NearbyLocationSource.none &&
        state.requests.isNotEmpty) {
      return;
    }
    emit(
      state.copyWith(
        status: _statusFor(failure),
        failure: failure,
        isRefreshing: false,
      ),
    );
  }

  /// Shows the consent/location explanation and asks for device location.
  Future<void> requestDeviceLocation() async {
    if (_locationRequestInFlight) {
      return;
    }
    _locationRequestInFlight = true;
    _preferDeviceLocation = true;
    _fetchSequence++;
    emit(
      state.copyWith(
        status: NearbyRequestsStatus.loading,
        isRefreshing: false,
        failure: null,
      ),
    );
    try {
      final result = await _getCurrentLocation(const NoParams());
      if (isClosed) {
        return;
      }
      await result.fold<Future<void>>(
        (failure) async {
          emit(
            state.copyWith(
              status: _locationStatusFor(failure),
              failure: failure,
              isRefreshing: false,
            ),
          );
        },
        (location) async {
          _location = location.point;
          await _fetchRequests(
            location: location.point,
            source: NearbyLocationSource.device,
            showLoading: true,
          );
        },
      );
    } finally {
      _locationRequestInFlight = false;
    }
  }

  NearbyRequestsStatus _locationStatusFor(Failure failure) {
    if (failure is LocationFailure) {
      return switch (failure.reason) {
        LocationFailureReason.permissionDenied ||
        LocationFailureReason.permissionDeniedForever =>
          NearbyRequestsStatus.locationPermissionDenied,
        LocationFailureReason.servicesDisabled =>
          NearbyRequestsStatus.locationServicesDisabled,
        LocationFailureReason.unavailable =>
          NearbyRequestsStatus.locationUnavailable,
      };
    }
    return _statusFor(failure);
  }

  Future<void> _fetchRequests({
    required GeoPoint location,
    required NearbyLocationSource source,
    bool showLoading = false,
    bool isRefresh = false,
  }) async {
    final sequence = ++_fetchSequence;
    _lastFetchAt = _clock();
    if (showLoading || state.requests.isEmpty) {
      emit(
        state.copyWith(
          status: NearbyRequestsStatus.loading,
          locationSource: source,
          isRefreshing: false,
          failure: null,
        ),
      );
    } else if (isRefresh) {
      emit(
        state.copyWith(
          isRefreshing: true,
          locationSource: source,
          failure: null,
        ),
      );
    } else {
      emit(
        state.copyWith(
          isRefreshing: true,
          locationSource: source,
          failure: null,
        ),
      );
    }

    final result = await _getNearbyRequests(
      GetNearbyRequestsParams(
        latitude: location.latitude,
        longitude: location.longitude,
        radiusKm: state.radiusKm,
      ),
    );
    if (isClosed || sequence != _fetchSequence) {
      return;
    }

    await result.fold<Future<void>>(
      (failure) async {
        emit(
          state.copyWith(
            status: _statusFor(failure),
            isRefreshing: false,
            failure: failure,
            locationSource: source,
          ),
        );
      },
      (requests) async {
        final compatibleIds = await _computeCompatibleIds(requests);
        if (isClosed || sequence != _fetchSequence) {
          return;
        }
        emit(
          state.copyWith(
            status: requests.isEmpty
                ? NearbyRequestsStatus.empty
                : NearbyRequestsStatus.success,
            requests: requests,
            compatibleRequestIds: compatibleIds,
            isDonor: _donorProfile != null,
            isRefreshing: false,
            failure: null,
            locationSource: source,
          ),
        );
      },
    );
  }

  Future<Set<String>> _computeCompatibleIds(
    List<NearbyRequest> requests,
  ) async {
    final donor = _donorProfile;
    if (donor == null || requests.isEmpty) {
      return const {};
    }
    final ids = <String>{};
    for (final request in requests) {
      final result = await _isCompatible(
        IsCompatibleParams(
          donor: donor.bloodGroup,
          patient: request.patientBloodGroup,
        ),
      );
      if (result.getOrElse((_) => false)) {
        ids.add(request.id);
      }
    }
    return ids;
  }

  Future<void> _updateCompatibilityForCurrentRequests() async {
    final ids = await _computeCompatibleIds(state.requests);
    if (isClosed) {
      return;
    }
    emit(state.copyWith(compatibleRequestIds: ids));
  }

  /// Selects the query radius, refetching when coordinates are available.
  Future<void> setRadius(int radiusKm) async {
    if (radiusKm == state.radiusKm) {
      return;
    }
    emit(state.copyWith(radiusKm: radiusKm));
    final location = _location;
    if (location == null || _locationRequestInFlight) {
      return;
    }
    if (state.status == NearbyRequestsStatus.needsLocationExplanation ||
        state.locationSource == NearbyLocationSource.none) {
      return;
    }
    await _fetchRequests(
      location: location,
      source: state.locationSource,
      showLoading: true,
    );
  }

  /// Applies the client-side filter without any network call.
  void setFilter(NearbyFilter filter) {
    if (filter == state.filter) {
      return;
    }
    emit(state.copyWith(filter: filter));
  }

  /// Pull-to-refresh / foreground refresh, throttled to once per 10 seconds.
  Future<void> refresh() async {
    if (_locationRequestInFlight) {
      return;
    }
    final location = _location;
    if (location == null || _locationRequestInFlight) {
      return;
    }
    if (state.status == NearbyRequestsStatus.needsLocationExplanation ||
        state.status == NearbyRequestsStatus.initial) {
      return;
    }
    if (!_canFetchNow()) {
      return;
    }
    if (_preferDeviceLocation) {
      await requestDeviceLocation();
      return;
    }
    await _fetchRequests(
      location: location,
      source: state.locationSource,
      isRefresh: true,
    );
  }

  /// Refreshes when the app returns to the foreground.
  Future<void> onAppResumed() async {
    if (!_didInitialLocationSetup || _locationRequestInFlight) {
      return;
    }
    if (state.status == NearbyRequestsStatus.initial ||
        state.status == NearbyRequestsStatus.needsLocationExplanation) {
      return;
    }
    if (_preferDeviceLocation) {
      if (_isLocationIssue(state.status)) {
        await requestDeviceLocation();
        return;
      }
      if (!_canFetchNow()) {
        return;
      }
      await requestDeviceLocation();
      return;
    }
    await refresh();
  }

  bool _isLocationIssue(NearbyRequestsStatus status) {
    return status == NearbyRequestsStatus.locationPermissionDenied ||
        status == NearbyRequestsStatus.locationServicesDisabled ||
        status == NearbyRequestsStatus.locationUnavailable;
  }

  bool _canFetchNow() {
    final last = _lastFetchAt;
    if (last == null) {
      return true;
    }
    return _clock().difference(last) >= nearbyRefreshThrottle;
  }

  /// Retries the current failure, bypassing the refresh throttle.
  Future<void> retry() async {
    if (_locationRequestInFlight) {
      return;
    }
    if (_isLocationIssue(state.status)) {
      await requestDeviceLocation();
      return;
    }
    if (_location == null) {
      await requestDeviceLocation();
      return;
    }
    await _fetchRequests(
      location: _location!,
      source: state.locationSource,
      showLoading: true,
    );
  }

  /// Opens the relevant OS settings screen; returns a failure when unable.
  Future<Failure?> openSettings() async {
    final target = state.status == NearbyRequestsStatus.locationServicesDisabled
        ? LocationSettingsTarget.location
        : LocationSettingsTarget.app;
    final result = await _openSettings(OpenSettingsParams(target));
    return result.fold((failure) => failure, (_) => null);
  }

  NearbyRequestsStatus _statusFor(Failure failure) {
    return failure is NetworkFailure
        ? NearbyRequestsStatus.offline
        : NearbyRequestsStatus.failure;
  }
}
