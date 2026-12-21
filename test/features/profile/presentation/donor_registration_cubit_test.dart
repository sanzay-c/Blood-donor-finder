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
import 'package:blood_donor_finder/features/profile/domain/usecases/open_settings.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/save_donor_profile.dart';
import 'package:blood_donor_finder/features/profile/presentation/bloc/donor_registration_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetCurrentLocation extends Mock implements GetCurrentLocation {}

class MockSaveDonorProfile extends Mock implements SaveDonorProfile {}

class MockOpenSettings extends Mock implements OpenSettings {}

void main() {
  late MockGetCurrentLocation getCurrentLocation;
  late MockSaveDonorProfile saveDonorProfile;
  late MockOpenSettings openSettings;

  const kathmandu = District(en: 'Kathmandu', ne: 'काठमाडौं');
  const location = GeoPoint(latitude: 27.72, longitude: 85.32);
  const resolvedLocation = LocationResult(point: location, district: kathmandu);
  final adultDob = DateTime(DateTime.now().year - 25, 1, 1);
  final savedProfile = DonorProfile(
    bloodGroup: BloodGroup.oPositive,
    dateOfBirth: adultDob,
    district: 'Kathmandu',
    latitude: 27.72,
    longitude: 85.32,
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      SaveDonorProfileParams(
        bloodGroup: BloodGroup.oPositive,
        dateOfBirth: DateTime(2000),
        district: kathmandu,
        latitude: 27.72,
        longitude: 85.32,
        isAvailable: true,
        consent: true,
      ),
    );
    registerFallbackValue(const OpenSettingsParams(LocationSettingsTarget.app));
  });

  setUp(() {
    getCurrentLocation = MockGetCurrentLocation();
    saveDonorProfile = MockSaveDonorProfile();
    openSettings = MockOpenSettings();
  });

  DonorRegistrationCubit buildCubit() => DonorRegistrationCubit(
    getCurrentLocation,
    saveDonorProfile,
    openSettings,
  );

  Future<void> fillValidFlow(DonorRegistrationCubit cubit) async {
    cubit
      ..selectBloodGroup(BloodGroup.oPositive)
      ..nextStep()
      ..selectDateOfBirth(adultDob)
      ..nextStep();
    when(
      () => getCurrentLocation(any()),
    ).thenAnswer((_) async => const Right(resolvedLocation));
    await cubit.locate();
    cubit
      ..nextStep()
      ..selectDistrict(kathmandu)
      ..nextStep()
      ..setNeverDonated(true)
      ..nextStep()
      ..setConsent(true);
  }

  test('starts at blood group and requires each step before advancing', () {
    final cubit = buildCubit();
    addTearDown(cubit.close);

    expect(cubit.state.step, DonorRegistrationStep.bloodGroup);
    expect(cubit.state.stepNumber, 1);
    expect(cubit.state.totalSteps, 6);
    expect(cubit.state.canContinue, isFalse);

    cubit.nextStep();
    expect(cubit.state.step, DonorRegistrationStep.bloodGroup);

    cubit.selectBloodGroup(BloodGroup.oPositive);
    expect(cubit.state.canContinue, isTrue);
    cubit.nextStep();
    expect(cubit.state.step, DonorRegistrationStep.dateOfBirth);

    cubit.nextStep();
    expect(cubit.state.step, DonorRegistrationStep.dateOfBirth);

    cubit.selectDateOfBirth(DateTime(DateTime.now().year - 10));
    expect(cubit.state.dateOfBirthErrorCode, BackendErrorCode.mustBe18);
    expect(cubit.state.canContinue, isFalse);

    cubit.selectDateOfBirth(adultDob);
    expect(cubit.state.dateOfBirthErrorCode, isNull);
    expect(cubit.state.canContinue, isTrue);
    cubit.nextStep();
    expect(cubit.state.step, DonorRegistrationStep.location);
  });

  test('previousStep moves back but stays on the first step', () {
    final cubit = buildCubit();
    addTearDown(cubit.close);

    cubit
      ..previousStep()
      ..selectBloodGroup(BloodGroup.aPositive)
      ..nextStep()
      ..previousStep();

    expect(cubit.state.step, DonorRegistrationStep.bloodGroup);
    expect(cubit.state.bloodGroup, BloodGroup.aPositive);
  });

  test('locate emits loading and stores the returned point', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    final states = <DonorRegistrationState>[];
    final subscription = cubit.stream.listen(states.add);
    addTearDown(subscription.cancel);
    when(
      () => getCurrentLocation(any()),
    ).thenAnswer((_) async => const Right(resolvedLocation));

    await cubit.locate();

    expect(states.first.isLocating, isTrue);
    expect(cubit.state.isLocating, isFalse);
    expect(cubit.state.location, location);
    expect(cubit.state.district, kathmandu);
    expect(cubit.state.locationFailure, isNull);
  });

  test('locate stores a location failure', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    when(() => getCurrentLocation(any())).thenAnswer(
      (_) async => const Left(
        LocationFailure(LocationFailureReason.permissionDeniedForever),
      ),
    );

    await cubit.locate();

    expect(cubit.state.isLocating, isFalse);
    expect(
      cubit.state.locationErrorReason,
      LocationFailureReason.permissionDeniedForever,
    );
    expect(cubit.state.canContinue, isFalse);
  });

  test('district and last donation steps validate before consent', () {
    final cubit = buildCubit();
    addTearDown(cubit.close);

    cubit
      ..selectBloodGroup(BloodGroup.bPositive)
      ..nextStep()
      ..selectDateOfBirth(adultDob)
      ..nextStep();
    when(
      () => getCurrentLocation(any()),
    ).thenAnswer((_) async => const Right(resolvedLocation));
    return cubit.locate().then((_) {
      cubit
        ..nextStep()
        ..selectDistrict(kathmandu)
        ..nextStep()
        ..setLastDonationDate(DateTime.now().add(const Duration(days: 1)));
      expect(cubit.state.lastDonationErrorCode, BackendErrorCode.invalidDate);
      expect(cubit.state.canContinue, isFalse);

      cubit
        ..setNeverDonated(true)
        ..nextStep();
      expect(cubit.state.step, DonorRegistrationStep.consent);
      expect(cubit.state.noLastDonation, isTrue);
      expect(cubit.state.lastDonationDate, isNull);
      expect(cubit.state.canRegister, isFalse);

      cubit.setConsent(true);
      expect(cubit.state.canRegister, isTrue);
    });
  });

  test('register sends all values and saves the profile', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await fillValidFlow(cubit);
    when(
      () => saveDonorProfile(any()),
    ).thenAnswer((_) async => Right(savedProfile));

    await cubit.register();

    final params =
        verify(() => saveDonorProfile(captureAny())).captured.single
            as SaveDonorProfileParams;
    expect(params.bloodGroup, BloodGroup.oPositive);
    expect(params.dateOfBirth, adultDob);
    expect(params.district, kathmandu);
    expect(params.latitude, 27.72);
    expect(params.longitude, 85.32);
    expect(params.isAvailable, isTrue);
    expect(params.consent, isTrue);
    expect(params.lastDonationDate, isNull);
    expect(cubit.state.isSaving, isFalse);
    expect(cubit.state.isSaved, isTrue);
    expect(cubit.state.savedProfile, savedProfile);
  });

  test('register surfaces backend failures without losing the form', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await fillValidFlow(cubit);
    when(() => saveDonorProfile(any())).thenAnswer(
      (_) async => const Left(ServerFailure(code: 'phone_required')),
    );

    await cubit.register();

    expect(cubit.state.isSaving, isFalse);
    expect(cubit.state.isSaved, isFalse);
    expect(cubit.state.failure, const ServerFailure(code: 'phone_required'));
    expect(cubit.state.consent, isTrue);

    cubit.clearFailure();
    expect(cubit.state.failure, isNull);
  });

  test('register ignores a second tap while saving', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await fillValidFlow(cubit);
    final completer = Completer<Either<Failure, DonorProfile>>();
    when(() => saveDonorProfile(any())).thenAnswer((_) => completer.future);

    final first = cubit.register();
    final second = cubit.register();
    expect(cubit.state.isSaving, isTrue);
    verify(() => saveDonorProfile(any())).called(1);

    completer.complete(Right(savedProfile));
    await Future.wait([first, second]);
    expect(cubit.state.isSaved, isTrue);
  });

  test('openSettings forwards app and location settings targets', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    when(() => openSettings(any())).thenAnswer((_) async => const Right(unit));

    await cubit.openSettings(LocationSettingsTarget.app);
    await cubit.openSettings(LocationSettingsTarget.location);

    verify(
      () => openSettings(const OpenSettingsParams(LocationSettingsTarget.app)),
    ).called(1);
    verify(
      () => openSettings(
        const OpenSettingsParams(LocationSettingsTarget.location),
      ),
    ).called(1);
  });
}
