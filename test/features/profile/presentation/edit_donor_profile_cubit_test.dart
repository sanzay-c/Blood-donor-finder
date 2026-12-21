import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/district.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/location_result.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/location_service.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/get_current_location.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/get_my_donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/open_settings.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/save_donor_profile.dart';
import 'package:blood_donor_finder/features/profile/presentation/bloc/edit_donor_profile_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetMyDonorProfile extends Mock implements GetMyDonorProfile {}

class MockSaveDonorProfile extends Mock implements SaveDonorProfile {}

class MockGetCurrentLocation extends Mock implements GetCurrentLocation {}

class MockOpenSettings extends Mock implements OpenSettings {}

void main() {
  late MockGetMyDonorProfile getMyDonorProfile;
  late MockSaveDonorProfile saveDonorProfile;
  late MockGetCurrentLocation getCurrentLocation;
  late MockOpenSettings openSettings;

  const kathmandu = District(en: 'Kathmandu', ne: 'काठमाडौं');
  final dateOfBirth = DateTime(2000, 5, 14);
  final lastDonation = DateTime(2026, 8, 20);
  final profile = DonorProfile(
    bloodGroup: BloodGroup.oPositive,
    dateOfBirth: dateOfBirth,
    district: 'Kathmandu',
    latitude: 27.72,
    longitude: 85.32,
    isAvailable: true,
    lastDonationDate: lastDonation,
    verified: true,
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      SaveDonorProfileParams(
        bloodGroup: BloodGroup.oPositive,
        dateOfBirth: dateOfBirth,
        district: kathmandu,
        latitude: 27.72,
        longitude: 85.32,
        isAvailable: true,
        consent: false,
      ),
    );
    registerFallbackValue(const OpenSettingsParams(LocationSettingsTarget.app));
  });

  setUp(() {
    getMyDonorProfile = MockGetMyDonorProfile();
    saveDonorProfile = MockSaveDonorProfile();
    getCurrentLocation = MockGetCurrentLocation();
    openSettings = MockOpenSettings();
  });

  EditDonorProfileCubit buildCubit() => EditDonorProfileCubit(
    getMyDonorProfile,
    saveDonorProfile,
    getCurrentLocation,
    openSettings,
  );

  Future<EditDonorProfileCubit> loadedCubit() async {
    when(
      () => getMyDonorProfile(any()),
    ).thenAnswer((_) async => Right(profile));
    final cubit = buildCubit();
    await cubit.load();
    return cubit;
  }

  test('load prefills the form from the existing profile', () async {
    final cubit = await loadedCubit();
    addTearDown(cubit.close);

    expect(cubit.state.status, EditDonorProfileStatus.ready);
    expect(cubit.state.profile, profile);
    expect(cubit.state.bloodGroup, BloodGroup.oPositive);
    expect(cubit.state.dateOfBirth, dateOfBirth);
    expect(cubit.state.district, kathmandu);
    expect(
      cubit.state.location,
      const GeoPoint(latitude: 27.72, longitude: 85.32),
    );
    expect(cubit.state.lastDonationDate, lastDonation);
    expect(cubit.state.noLastDonation, isFalse);
    expect(cubit.state.isAvailable, isTrue);
    expect(cubit.state.canSave, isTrue);
  });

  test('load maps a missing profile to notFound', () async {
    when(
      () => getMyDonorProfile(any()),
    ).thenAnswer((_) async => const Right<Failure, DonorProfile?>(null));
    final cubit = buildCubit();
    addTearDown(cubit.close);

    await cubit.load();

    expect(cubit.state.status, EditDonorProfileStatus.loadFailure);
    expect(cubit.state.notFound, isTrue);
    expect(cubit.state.failure, isA<UnknownFailure>());
  });

  test('load surfaces repository failures', () async {
    when(
      () => getMyDonorProfile(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure('offline')));
    final cubit = buildCubit();
    addTearDown(cubit.close);

    await cubit.load();

    expect(cubit.state.status, EditDonorProfileStatus.loadFailure);
    expect(cubit.state.notFound, isFalse);
    expect(cubit.state.failure, const NetworkFailure('offline'));
  });

  test('loads a profile without location or last donation', () async {
    final bare = DonorProfile(
      bloodGroup: BloodGroup.aNegative,
      dateOfBirth: dateOfBirth,
      district: 'Somewhere New',
    );
    when(() => getMyDonorProfile(any())).thenAnswer((_) async => Right(bare));
    final cubit = buildCubit();
    addTearDown(cubit.close);

    await cubit.load();

    expect(cubit.state.location, isNull);
    expect(cubit.state.noLastDonation, isTrue);
    expect(
      cubit.state.district,
      const District(en: 'Somewhere New', ne: 'Somewhere New'),
    );
    expect(cubit.state.canSave, isFalse);
  });

  test('updateLocation stores the new point', () async {
    final cubit = await loadedCubit();
    addTearDown(cubit.close);
    const point = GeoPoint(latitude: 27.67, longitude: 85.32);
    when(() => getCurrentLocation(any())).thenAnswer(
      (_) async =>
          const Right(LocationResult(point: point, district: kathmandu)),
    );

    await cubit.updateLocation();

    expect(cubit.state.location, point);
    expect(cubit.state.district, kathmandu);
    expect(cubit.state.isLocating, isFalse);
    expect(cubit.state.locationFailure, isNull);
  });

  test('updateLocation stores permission failures', () async {
    final cubit = await loadedCubit();
    addTearDown(cubit.close);
    when(() => getCurrentLocation(any())).thenAnswer(
      (_) async =>
          const Left(LocationFailure(LocationFailureReason.permissionDenied)),
    );

    await cubit.updateLocation();

    expect(
      cubit.state.locationErrorReason,
      LocationFailureReason.permissionDenied,
    );
    expect(cubit.state.location, isNotNull);
    expect(cubit.state.isLocating, isFalse);
  });

  test('save sends the form values with consent false', () async {
    final cubit = await loadedCubit();
    addTearDown(cubit.close);
    final updated = DonorProfile(
      bloodGroup: BloodGroup.oPositive,
      dateOfBirth: dateOfBirth,
      district: 'Kathmandu',
      latitude: 27.67,
      longitude: 85.32,
      isAvailable: false,
      verified: true,
    );
    when(() => saveDonorProfile(any())).thenAnswer((_) async => Right(updated));
    when(() => getCurrentLocation(any())).thenAnswer(
      (_) async => const Right(
        LocationResult(
          point: GeoPoint(latitude: 27.67, longitude: 85.32),
          district: kathmandu,
        ),
      ),
    );
    await cubit.updateLocation();
    cubit
      ..setAvailable(false)
      ..setNeverDonated(true);

    await cubit.save();

    final params =
        verify(() => saveDonorProfile(captureAny())).captured.single
            as SaveDonorProfileParams;
    expect(params.bloodGroup, BloodGroup.oPositive);
    expect(params.dateOfBirth, dateOfBirth);
    expect(params.district, kathmandu);
    expect(params.latitude, 27.67);
    expect(params.longitude, 85.32);
    expect(params.isAvailable, isFalse);
    expect(params.consent, isFalse);
    expect(params.lastDonationDate, isNull);
    expect(cubit.state.status, EditDonorProfileStatus.saved);
    expect(cubit.state.profile, updated);
  });

  test('save failure returns to ready and keeps form values', () async {
    final cubit = await loadedCubit();
    addTearDown(cubit.close);
    when(() => saveDonorProfile(any())).thenAnswer(
      (_) async => const Left(ServerFailure(code: 'phone_required')),
    );

    await cubit.save();

    expect(cubit.state.status, EditDonorProfileStatus.ready);
    expect(cubit.state.failure, const ServerFailure(code: 'phone_required'));
    expect(cubit.state.bloodGroup, BloodGroup.oPositive);
    expect(cubit.state.canSave, isTrue);
  });

  test(
    'save reports the first missing field without calling the backend',
    () async {
      final bare = DonorProfile(
        bloodGroup: BloodGroup.aNegative,
        dateOfBirth: dateOfBirth,
        district: 'Kathmandu',
      );
      when(() => getMyDonorProfile(any())).thenAnswer((_) async => Right(bare));
      final cubit = buildCubit();
      addTearDown(cubit.close);
      await cubit.load();

      await cubit.save();

      expect(
        cubit.state.failure,
        const ValidationFailure(
          'Invalid donor profile',
          BackendErrorCode.locationRequired,
        ),
      );
      verifyNever(() => saveDonorProfile(any()));
    },
  );

  test('underage date of birth blocks saving', () async {
    final cubit = await loadedCubit();
    addTearDown(cubit.close);

    cubit.selectDateOfBirth(DateTime(DateTime.now().year - 10));

    expect(cubit.state.dateOfBirthErrorCode, BackendErrorCode.mustBe18);
    expect(cubit.state.canSave, isFalse);
    await cubit.save();
    expect(
      cubit.state.failure,
      const ValidationFailure(
        'Invalid donor profile',
        BackendErrorCode.mustBe18,
      ),
    );
    verifyNever(() => saveDonorProfile(any()));
  });

  test(
    'future last donation blocks saving and neverDonated clears it',
    () async {
      final cubit = await loadedCubit();
      addTearDown(cubit.close);

      cubit.setLastDonationDate(DateTime.now().add(const Duration(days: 1)));
      expect(cubit.state.lastDonationErrorCode, BackendErrorCode.invalidDate);
      expect(cubit.state.canSave, isFalse);

      cubit.setNeverDonated(true);
      expect(cubit.state.lastDonationErrorCode, isNull);
      expect(cubit.state.lastDonationDate, isNull);
      expect(cubit.state.canSave, isTrue);
    },
  );

  test('save ignores a second tap while saving', () async {
    final cubit = await loadedCubit();
    addTearDown(cubit.close);
    final completer = Completer<Either<Failure, DonorProfile>>();
    when(() => saveDonorProfile(any())).thenAnswer((_) => completer.future);

    final first = cubit.save();
    final second = cubit.save();
    expect(cubit.state.status, EditDonorProfileStatus.saving);
    verify(() => saveDonorProfile(any())).called(1);

    completer.complete(Right(profile));
    await Future.wait([first, second]);
    expect(cubit.state.status, EditDonorProfileStatus.saved);
  });

  test('openSettings failure is shown as a location failure', () async {
    final cubit = await loadedCubit();
    addTearDown(cubit.close);
    when(
      () => openSettings(any()),
    ).thenAnswer((_) async => const Left(UnknownFailure()));

    await cubit.openSettings(LocationSettingsTarget.location);

    expect(cubit.state.locationFailure, const UnknownFailure());
    verify(
      () => openSettings(
        const OpenSettingsParams(LocationSettingsTarget.location),
      ),
    ).called(1);
  });
}
