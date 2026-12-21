import 'dart:async';

import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/get_my_donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/set_availability.dart';
import 'package:blood_donor_finder/features/profile/presentation/bloc/donor_profile_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetMyDonorProfile extends Mock implements GetMyDonorProfile {}

class MockSetAvailability extends Mock implements SetAvailability {}

void main() {
  late MockGetMyDonorProfile getMyDonorProfile;
  late MockSetAvailability setAvailability;

  final profile = DonorProfile(
    bloodGroup: BloodGroup.oPositive,
    dateOfBirth: DateTime(2000, 5, 14),
    district: 'Kathmandu',
    latitude: 27.72,
    longitude: 85.32,
  );
  final updated = DonorProfile(
    bloodGroup: profile.bloodGroup,
    dateOfBirth: profile.dateOfBirth,
    district: profile.district,
    latitude: profile.latitude,
    longitude: profile.longitude,
    isAvailable: false,
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      SetAvailabilityParams(profile: profile, isAvailable: false),
    );
  });

  setUp(() {
    getMyDonorProfile = MockGetMyDonorProfile();
    setAvailability = MockSetAvailability();
  });

  DonorProfileCubit buildCubit() =>
      DonorProfileCubit(getMyDonorProfile, setAvailability);

  test('starts in the initial state', () {
    final cubit = buildCubit();
    addTearDown(cubit.close);

    expect(cubit.state.status, DonorProfileStatus.initial);
    expect(cubit.state.profile, isNull);
    expect(cubit.state.hasProfile, isFalse);
  });

  test('load emits loading then the profile', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    final states = <DonorProfileState>[];
    final subscription = cubit.stream.listen(states.add);
    addTearDown(subscription.cancel);
    when(
      () => getMyDonorProfile(any()),
    ).thenAnswer((_) async => Right(profile));

    await cubit.load();
    await Future<void>.delayed(Duration.zero);

    expect(states, [
      const DonorProfileState(status: DonorProfileStatus.loading),
      DonorProfileState(status: DonorProfileStatus.loaded, profile: profile),
    ]);
  });

  test('load treats a missing profile as loaded without a profile', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    when(
      () => getMyDonorProfile(any()),
    ).thenAnswer((_) async => const Right<Failure, DonorProfile?>(null));

    await cubit.load();

    expect(cubit.state.status, DonorProfileStatus.loaded);
    expect(cubit.state.hasProfile, isFalse);
  });

  test('load stores failures', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    when(
      () => getMyDonorProfile(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure('offline')));

    await cubit.load();

    expect(cubit.state.status, DonorProfileStatus.failure);
    expect(cubit.state.failure, const NetworkFailure('offline'));
  });

  test('availability is ignored before the profile is loaded', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);

    await cubit.setAvailability(false);

    verifyNever(() => setAvailability(any()));
    expect(cubit.state.isSavingAvailability, isFalse);
  });

  test('availability shows saving, then stores the updated profile', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    when(
      () => getMyDonorProfile(any()),
    ).thenAnswer((_) async => Right(profile));
    await cubit.load();
    final completer = Completer<Either<Failure, DonorProfile>>();
    when(() => setAvailability(any())).thenAnswer((_) => completer.future);

    final saving = cubit.setAvailability(false);
    expect(cubit.state.isSavingAvailability, isTrue);
    final params =
        verify(() => setAvailability(captureAny())).captured.single
            as SetAvailabilityParams;
    expect(params.profile, profile);
    expect(params.isAvailable, isFalse);

    completer.complete(Right(updated));
    await saving;

    expect(cubit.state.isSavingAvailability, isFalse);
    expect(cubit.state.profile, updated);
    expect(cubit.state.availabilityFailure, isNull);
  });

  test('availability failure keeps the previous profile', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    when(
      () => getMyDonorProfile(any()),
    ).thenAnswer((_) async => Right(profile));
    await cubit.load();
    when(
      () => setAvailability(any()),
    ).thenAnswer((_) async => const Left(ServerFailure(code: 'not_allowed')));

    await cubit.setAvailability(false);

    expect(cubit.state.profile, profile);
    expect(cubit.state.isSavingAvailability, isFalse);
    expect(
      cubit.state.availabilityFailure,
      const ServerFailure(code: 'not_allowed'),
    );

    cubit.clearAvailabilityFailure();
    expect(cubit.state.availabilityFailure, isNull);
  });

  test('availability ignores a second toggle while saving', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    when(
      () => getMyDonorProfile(any()),
    ).thenAnswer((_) async => Right(profile));
    await cubit.load();
    final completer = Completer<Either<Failure, DonorProfile>>();
    when(() => setAvailability(any())).thenAnswer((_) => completer.future);

    final first = cubit.setAvailability(false);
    final second = cubit.setAvailability(true);
    verify(() => setAvailability(any())).called(1);

    completer.complete(Right(updated));
    await Future.wait([first, second]);
    expect(cubit.state.profile, updated);
  });
}
