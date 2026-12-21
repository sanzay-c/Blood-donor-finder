import 'dart:async';

import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/home/domain/constants/home_constants.dart';
import 'package:blood_donor_finder/features/home/domain/entities/blood_compatibility.dart';
import 'package:blood_donor_finder/features/home/domain/entities/nearby_filter.dart';
import 'package:blood_donor_finder/features/home/domain/entities/nearby_request.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/get_nearby_requests.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/is_compatible.dart';
import 'package:blood_donor_finder/features/home/presentation/bloc/nearby_requests_cubit.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/location_result.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/location_service.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/get_current_location.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/open_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetNearbyRequests extends Mock implements GetNearbyRequests {}

class MockGetCurrentLocation extends Mock implements GetCurrentLocation {}

class MockOpenSettings extends Mock implements OpenSettings {}

class MockIsCompatible extends Mock implements IsCompatible {}

void main() {
  late MockGetNearbyRequests getNearbyRequests;
  late MockGetCurrentLocation getCurrentLocation;
  late MockOpenSettings openSettings;
  late MockIsCompatible isCompatible;
  late DateTime now;

  const savedPoint = GeoPoint(latitude: 27.72, longitude: 85.32);
  const devicePoint = GeoPoint(latitude: 27.67, longitude: 85.31);
  final profile = DonorProfile(
    bloodGroup: BloodGroup.aPositive,
    dateOfBirth: DateTime(2000, 5, 14),
    district: 'Kathmandu',
    latitude: savedPoint.latitude,
    longitude: savedPoint.longitude,
  );

  final requests = [
    NearbyRequest(
      id: 'r1',
      patientBloodGroup: BloodGroup.aPositive,
      hospitalName: 'Bir Hospital',
      urgency: RequestUrgency.urgent,
      neededBy: DateTime(2026, 12, 22),
      distanceKm: 2.4,
    ),
    NearbyRequest(
      id: 'r2',
      patientBloodGroup: BloodGroup.bPositive,
      hospitalName: 'Patan Hospital',
      urgency: RequestUrgency.critical,
      neededBy: DateTime(2026, 12, 22),
      distanceKm: 3.8,
    ),
    NearbyRequest(
      id: 'r3',
      patientBloodGroup: BloodGroup.abPositive,
      hospitalName: 'Teaching Hospital',
      urgency: RequestUrgency.normal,
      neededBy: DateTime(2026, 12, 23),
      distanceKm: 6.1,
    ),
  ];

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const GetNearbyRequestsParams(
        latitude: 27.72,
        longitude: 85.32,
        radiusKm: 25,
      ),
    );
    registerFallbackValue(const OpenSettingsParams(LocationSettingsTarget.app));
    registerFallbackValue(
      const IsCompatibleParams(
        donor: BloodGroup.oNegative,
        patient: BloodGroup.aPositive,
      ),
    );
  });

  setUp(() {
    now = DateTime(2026, 12, 21, 10);
    getNearbyRequests = MockGetNearbyRequests();
    getCurrentLocation = MockGetCurrentLocation();
    openSettings = MockOpenSettings();
    isCompatible = MockIsCompatible();

    when(
      () => getNearbyRequests(any()),
    ).thenAnswer((_) async => Right(requests));
    when(() => getCurrentLocation(any())).thenAnswer(
      (_) async => const Right(LocationResult(point: devicePoint)),
    );
    when(
      () => openSettings(any()),
    ).thenAnswer((_) async => const Right(unit));
    when(() => isCompatible(any())).thenAnswer((invocation) async {
      final params = invocation.positionalArguments.first as IsCompatibleParams;
      return Right(
        BloodCompatibility.canDonate(params.donor, params.patient),
      );
    });
  });

  NearbyRequestsCubit buildCubit() => NearbyRequestsCubit(
    getNearbyRequests,
    getCurrentLocation,
    openSettings,
    isCompatible,
    clock: () => now,
  );

  GetNearbyRequestsParams paramsFor(
    double latitude,
    double longitude,
    int radiusKm,
  ) {
    return GetNearbyRequestsParams(
      latitude: latitude,
      longitude: longitude,
      radiusKm: radiusKm,
    );
  }

  test('starts in the initial state with default radius and filter', () {
    final cubit = buildCubit();
    addTearDown(cubit.close);

    expect(cubit.state.status, NearbyRequestsStatus.initial);
    expect(cubit.state.radiusKm, defaultNearbyRadiusKm);
    expect(cubit.state.filter, NearbyFilter.all);
    expect(cubit.state.locationSource, NearbyLocationSource.none);
    expect(cubit.state.hasLocation, isFalse);
    expect(cubit.state.requests, isEmpty);
    expect(cubit.state.compatibleRequestIds, isEmpty);
    expect(cubit.state.visibleRequests, isEmpty);
    expect(cubit.state.isDonor, isFalse);
  });

  test('a user without a donor profile sees the location explanation',
      () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);

    await cubit.setDonorProfile(null);

    expect(cubit.state.status, NearbyRequestsStatus.needsLocationExplanation);
    expect(cubit.state.locationSource, NearbyLocationSource.none);
    expect(cubit.state.isDonor, isFalse);
    verifyNever(() => getNearbyRequests(any()));
    verifyNever(() => getCurrentLocation(any()));
  });

  test('a donor with saved coordinates fetches immediately and computes compatibility',
      () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);

    await cubit.setDonorProfile(profile);

    expect(cubit.state.status, NearbyRequestsStatus.success);
    expect(cubit.state.locationSource, NearbyLocationSource.saved);
    expect(cubit.state.hasLocation, isTrue);
    expect(cubit.state.isDonor, isTrue);
    expect(cubit.state.requests, requests);
    expect(cubit.state.compatibleRequestIds, {'r1', 'r3'});
    expect(
      cubit.state.visibleRequests.map((request) => request.id),
      ['r1', 'r2', 'r3'],
    );
    verify(() => getNearbyRequests(paramsFor(27.72, 85.32, 25))).called(1);
    verifyNever(() => getCurrentLocation(any()));
  });

  test('empty nearby results use the empty status', () async {
    when(
      () => getNearbyRequests(any()),
    ).thenAnswer((_) async => const Right([]));
    final cubit = buildCubit();
    addTearDown(cubit.close);

    await cubit.setDonorProfile(profile);

    expect(cubit.state.status, NearbyRequestsStatus.empty);
    expect(cubit.state.requests, isEmpty);
    expect(cubit.state.compatibleRequestIds, isEmpty);
  });

  test('nearby failures map network errors to offline and others to failure',
      () async {
    when(
      () => getNearbyRequests(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure('offline')));
    final cubit = buildCubit();
    addTearDown(cubit.close);

    await cubit.setDonorProfile(profile);

    expect(cubit.state.status, NearbyRequestsStatus.offline);
    expect(cubit.state.failure, const NetworkFailure('offline'));
    expect(cubit.state.locationSource, NearbyLocationSource.saved);
    expect(cubit.state.isRefreshing, isFalse);

    when(
      () => getNearbyRequests(any()),
    ).thenAnswer((_) async => const Left(ServerFailure(code: 'server_error')));
    await cubit.retry();

    expect(cubit.state.status, NearbyRequestsStatus.failure);
    expect(cubit.state.failure, const ServerFailure(code: 'server_error'));
  });

  test('non-donor asks for device location then loads nearby requests',
      () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.setDonorProfile(null);

    final future = cubit.requestDeviceLocation();
    expect(cubit.state.status, NearbyRequestsStatus.loading);
    await future;

    expect(cubit.state.status, NearbyRequestsStatus.success);
    expect(cubit.state.locationSource, NearbyLocationSource.device);
    expect(cubit.state.isDonor, isFalse);
    expect(cubit.state.requests, requests);
    expect(cubit.state.compatibleRequestIds, isEmpty);
    verify(() => getCurrentLocation(const NoParams())).called(1);
    verify(() => getNearbyRequests(paramsFor(27.67, 85.31, 25))).called(1);
    verifyNever(() => isCompatible(any()));
  });

  test('device location failures map to specific location statuses', () async {
    final cases = <Failure, NearbyRequestsStatus>{
      const LocationFailure(LocationFailureReason.permissionDenied):
          NearbyRequestsStatus.locationPermissionDenied,
      const LocationFailure(LocationFailureReason.permissionDeniedForever):
          NearbyRequestsStatus.locationPermissionDenied,
      const LocationFailure(LocationFailureReason.servicesDisabled):
          NearbyRequestsStatus.locationServicesDisabled,
      const LocationFailure(LocationFailureReason.unavailable):
          NearbyRequestsStatus.locationUnavailable,
      const NetworkFailure('offline'): NearbyRequestsStatus.offline,
      const ServerFailure(code: 'server_error'):
          NearbyRequestsStatus.failure,
    };

    for (final entry in cases.entries) {
      when(
        () => getCurrentLocation(any()),
      ).thenAnswer((_) async => Left(entry.key));
      final cubit = buildCubit();
      addTearDown(cubit.close);
      await cubit.setDonorProfile(null);

      await cubit.requestDeviceLocation();

      expect(cubit.state.status, entry.value, reason: '${entry.key}');
      expect(cubit.state.failure, entry.key);
      expect(cubit.state.locationSource, NearbyLocationSource.none);
      verifyNever(() => getNearbyRequests(any()));
    }
  });

  test('only one device location request may be in flight', () async {
    final completer = Completer<Either<Failure, LocationResult>>();
    when(
      () => getCurrentLocation(any()),
    ).thenAnswer((_) => completer.future);
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.setDonorProfile(null);

    final first = cubit.requestDeviceLocation();
    await cubit.requestDeviceLocation();
    await cubit.retry();
    await cubit.refresh();

    verify(() => getCurrentLocation(any())).called(1);
    completer.complete(const Right(LocationResult(point: devicePoint)));
    await first;

    expect(cubit.state.status, NearbyRequestsStatus.success);
    expect(cubit.state.locationSource, NearbyLocationSource.device);
  });

  test('filters are client-side and never trigger a network call', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.setDonorProfile(profile);
    verify(() => getNearbyRequests(any())).called(1);

    cubit.setFilter(NearbyFilter.urgentOrCritical);
    expect(
      cubit.state.visibleRequests.map((request) => request.id),
      ['r1', 'r2'],
    );
    expect(cubit.state.requests, requests);

    cubit.setFilter(NearbyFilter.canDonateTo);
    expect(
      cubit.state.visibleRequests.map((request) => request.id),
      ['r1', 'r3'],
    );

    cubit.setFilter(NearbyFilter.all);
    expect(cubit.state.visibleRequests.length, 3);

    cubit.setFilter(NearbyFilter.all);
    verifyNoMoreInteractions(getNearbyRequests);
  });

  test('changing radius refetches with coordinates and same source', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.setDonorProfile(profile);
    verify(() => getNearbyRequests(paramsFor(27.72, 85.32, 25))).called(1);

    await cubit.setRadius(10);

    expect(cubit.state.radiusKm, 10);
    expect(cubit.state.status, NearbyRequestsStatus.success);
    expect(cubit.state.locationSource, NearbyLocationSource.saved);
    verify(() => getNearbyRequests(paramsFor(27.72, 85.32, 10))).called(1);

    await cubit.setRadius(10);
    verifyNoMoreInteractions(getNearbyRequests);
  });

  test('changing radius before location is known does not fetch', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.setDonorProfile(null);

    await cubit.setRadius(50);

    expect(cubit.state.radiusKm, 50);
    expect(cubit.state.status, NearbyRequestsStatus.needsLocationExplanation);
    verifyNever(() => getNearbyRequests(any()));
  });

  test('refresh is throttled for 10 seconds', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.setDonorProfile(profile);
    verify(() => getNearbyRequests(any())).called(1);

    now = now.add(const Duration(seconds: 9));
    await cubit.refresh();
    verifyNever(() => getNearbyRequests(any()));

    now = now.add(const Duration(seconds: 1));
    final states = <NearbyRequestsState>[];
    final subscription = cubit.stream.listen(states.add);
    addTearDown(subscription.cancel);
    await cubit.refresh();
    await Future<void>.delayed(Duration.zero);
    verify(() => getNearbyRequests(any())).called(1);
    expect(states.any((state) => state.isRefreshing), isTrue);
    expect(states.last.isRefreshing, isFalse);
    expect(cubit.state.status, NearbyRequestsStatus.success);
    expect(cubit.state.isRefreshing, isFalse);

    now = now.add(const Duration(seconds: 10));
    await cubit.refresh();
    verify(() => getNearbyRequests(any())).called(1);
  });

  test('retry bypasses the refresh throttle and shows loading', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.setDonorProfile(profile);
    verify(() => getNearbyRequests(any())).called(1);

    now = now.add(const Duration(seconds: 1));
    final states = <NearbyRequestsState>[];
    final subscription = cubit.stream.listen(states.add);
    addTearDown(subscription.cancel);
    await cubit.retry();

    verify(() => getNearbyRequests(any())).called(1);
    expect(states.first.status, NearbyRequestsStatus.loading);
    expect(cubit.state.status, NearbyRequestsStatus.success);
  });

  test('onAppResumed respects the refresh throttle and explanation state',
      () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.onAppResumed();
    verifyNever(() => getNearbyRequests(any()));

    await cubit.setDonorProfile(profile);
    verify(() => getNearbyRequests(any())).called(1);

    now = now.add(const Duration(seconds: 5));
    await cubit.onAppResumed();
    verifyNever(() => getNearbyRequests(any()));

    now = now.add(const Duration(seconds: 5));
    await cubit.onAppResumed();
    verify(() => getNearbyRequests(any())).called(1);

    final other = buildCubit();
    addTearDown(other.close);
    await other.setDonorProfile(null);
    await other.onAppResumed();
    verifyNever(() => getCurrentLocation(any()));
  });

  test('openSettings targets location settings for disabled services, app otherwise',
      () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.setDonorProfile(null);

    when(() => getCurrentLocation(any())).thenAnswer(
      (_) async => const Left(
        LocationFailure(LocationFailureReason.servicesDisabled),
      ),
    );
    await cubit.requestDeviceLocation();

    expect(await cubit.openSettings(), isNull);
    verify(
      () => openSettings(
        const OpenSettingsParams(LocationSettingsTarget.location),
      ),
    ).called(1);

    when(() => getCurrentLocation(any())).thenAnswer(
      (_) async => const Left(
        LocationFailure(LocationFailureReason.permissionDenied),
      ),
    );
    await cubit.requestDeviceLocation();

    when(
      () => openSettings(any()),
    ).thenAnswer((_) async => const Left(UnknownFailure('could not open')));
    expect(
      await cubit.openSettings(),
      const UnknownFailure('could not open'),
    );
    verify(
      () => openSettings(
        const OpenSettingsParams(LocationSettingsTarget.app),
      ),
    ).called(1);
  });

  test('profile without saved location uses device location and stays donor',
      () async {
    final noLocation = DonorProfile(
      bloodGroup: BloodGroup.aPositive,
      dateOfBirth: DateTime(2000, 5, 14),
      district: 'Kathmandu',
    );
    final cubit = buildCubit();
    addTearDown(cubit.close);

    await cubit.setDonorProfile(noLocation);
    expect(cubit.state.status, NearbyRequestsStatus.needsLocationExplanation);
    expect(cubit.state.isDonor, isTrue);

    await cubit.requestDeviceLocation();

    expect(cubit.state.status, NearbyRequestsStatus.success);
    expect(cubit.state.locationSource, NearbyLocationSource.device);
    expect(cubit.state.isDonor, isTrue);
    expect(cubit.state.compatibleRequestIds, {'r1', 'r3'});
  });

  test('removing the donor profile clears compatibility for device results',
      () async {
    final noLocation = DonorProfile(
      bloodGroup: BloodGroup.aPositive,
      dateOfBirth: DateTime(2000, 5, 14),
      district: 'Kathmandu',
    );
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.setDonorProfile(noLocation);
    await cubit.requestDeviceLocation();
    expect(cubit.state.compatibleRequestIds, {'r1', 'r3'});
    cubit.setFilter(NearbyFilter.canDonateTo);

    await cubit.setDonorProfile(null);

    expect(cubit.state.status, NearbyRequestsStatus.success);
    expect(cubit.state.locationSource, NearbyLocationSource.device);
    expect(cubit.state.isDonor, isFalse);
    expect(cubit.state.compatibleRequestIds, isEmpty);
    expect(cubit.state.filter, NearbyFilter.all);
    expect(cubit.state.requests, requests);
  });

  test('new saved location refetches for a donor', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.setDonorProfile(profile);
    verify(() => getNearbyRequests(paramsFor(27.72, 85.32, 25))).called(1);

    await cubit.setDonorProfile(
      profile.copyWith(latitude: 27.67, longitude: 85.31),
    );

    verify(() => getNearbyRequests(paramsFor(27.67, 85.31, 25))).called(1);
  });

  test('handleProfileFailure reports failures before the first load',
      () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);

    cubit.handleProfileFailure(const NetworkFailure('offline'));
    expect(cubit.state.status, NearbyRequestsStatus.offline);
    expect(cubit.state.failure, const NetworkFailure('offline'));
    expect(cubit.state.isRefreshing, isFalse);

    cubit.handleProfileFailure(const ServerFailure(code: 'server_error'));
    expect(cubit.state.status, NearbyRequestsStatus.failure);
  });
}
