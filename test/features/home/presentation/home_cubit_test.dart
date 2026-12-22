import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/events/request_refresh_signal.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/home/domain/entities/eligibility.dart';
import 'package:blood_donor_finder/features/home/domain/entities/my_open_request.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/calculate_eligibility.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/get_donation_gap_days.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/get_my_display_name.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/get_my_open_requests.dart';
import 'package:blood_donor_finder/features/home/presentation/bloc/home_cubit.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetMyDisplayName extends Mock implements GetMyDisplayName {}

class MockGetMyOpenRequests extends Mock implements GetMyOpenRequests {}

class MockGetDonationGapDays extends Mock implements GetDonationGapDays {}

class MockCalculateEligibility extends Mock implements CalculateEligibility {}

void main() {
  late MockGetMyDisplayName getMyDisplayName;
  late MockGetMyOpenRequests getMyOpenRequests;
  late MockGetDonationGapDays getDonationGapDays;
  late MockCalculateEligibility calculateEligibility;
  late RequestRefreshSignal refreshSignal;

  final profile = DonorProfile(
    bloodGroup: BloodGroup.oPositive,
    dateOfBirth: DateTime(2000, 5, 14),
    district: 'Kathmandu',
    latitude: 27.72,
    longitude: 85.32,
    lastDonationDate: DateTime(2026, 10, 1),
  );
  const eligible = Eligibility(canDonateNow: true, daysRemaining: 0);
  const notEligible = Eligibility(
    canDonateNow: false,
    daysRemaining: 6,
    nextEligibleDate: null,
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const CalculateEligibilityParams(
        lastDonationDate: null,
        donationGapDays: 90,
      ),
    );
  });

  setUp(() {
    getMyDisplayName = MockGetMyDisplayName();
    getMyOpenRequests = MockGetMyOpenRequests();
    getDonationGapDays = MockGetDonationGapDays();
    calculateEligibility = MockCalculateEligibility();
    refreshSignal = RequestRefreshSignal();
    addTearDown(refreshSignal.dispose);

    when(
      () => getMyDisplayName(any()),
    ).thenAnswer((_) async => const Right('Asha Rai'));
    when(
      () => getMyOpenRequests(any()),
    ).thenAnswer((_) async => const Right([]));
    when(
      () => getDonationGapDays(any()),
    ).thenAnswer((_) async => const Right(90));
    when(
      () => calculateEligibility(any()),
    ).thenAnswer((_) async => const Right(eligible));
  });

  HomeCubit buildCubit() => HomeCubit(
    getMyDisplayName,
    getMyOpenRequests,
    getDonationGapDays,
    calculateEligibility,
    refreshSignal,
  );

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('starts in the initial state', () {
    final cubit = buildCubit();
    addTearDown(cubit.close);

    expect(cubit.state.greetingStatus, HomeSectionStatus.initial);
    expect(cubit.state.myRequestsStatus, HomeSectionStatus.initial);
    expect(cubit.state.eligibilityStatus, HomeSectionStatus.initial);
    expect(cubit.state.firstName, isEmpty);
  });

  test('loads greeting, own requests, and waits for a profile for eligibility',
      () async {
    final own = [
      MyOpenRequest(
        id: 'req-1',
        patientBloodGroup: BloodGroup.aPositive,
        units: 2,
        hospitalName: 'Bir Hospital',
        neededBy: DateTime(2026, 12, 23),
      ),
    ];
    when(
      () => getMyDisplayName(any()),
    ).thenAnswer((_) async => const Right('  Asha   Rai '));
    when(
      () => getMyOpenRequests(any()),
    ).thenAnswer((_) async => Right(own));

    final cubit = buildCubit();
    addTearDown(cubit.close);

    await cubit.load();
    await settle();

    expect(cubit.state.greetingStatus, HomeSectionStatus.success);
    expect(cubit.state.displayName, 'Asha   Rai');
    expect(cubit.state.firstName, 'Asha');
    expect(cubit.state.myRequestsStatus, HomeSectionStatus.success);
    expect(cubit.state.myRequests, own);
    expect(cubit.state.eligibilityStatus, HomeSectionStatus.loading);
    verifyNever(() => calculateEligibility(any()));

    cubit.setDonorProfile(profile);
    await settle();

    expect(cubit.state.eligibilityStatus, HomeSectionStatus.success);
    expect(cubit.state.eligibility, eligible);
    verify(
      () => calculateEligibility(
        CalculateEligibilityParams(
          lastDonationDate: profile.lastDonationDate,
          donationGapDays: 90,
        ),
      ),
    ).called(1);
  });

  test('empty own requests use the empty status', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);

    await cubit.load();
    await settle();

    expect(cubit.state.myRequestsStatus, HomeSectionStatus.empty);
    expect(cubit.state.myRequests, isEmpty);
  });

  test('stores greeting and own-request failures independently', () async {
    when(
      () => getMyDisplayName(any()),
    ).thenAnswer((_) async => const Left(ServerFailure(code: 'server_error')));
    when(
      () => getMyOpenRequests(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure('offline')));

    final cubit = buildCubit();
    addTearDown(cubit.close);

    await cubit.load();
    await settle();

    expect(cubit.state.greetingStatus, HomeSectionStatus.failure);
    expect(cubit.state.displayName, isEmpty);
    expect(cubit.state.greetingFailure, const ServerFailure(code: 'server_error'));
    expect(cubit.state.myRequestsStatus, HomeSectionStatus.offline);
    expect(cubit.state.myRequestsFailure, const NetworkFailure('offline'));
    expect(cubit.state.eligibilityStatus, HomeSectionStatus.loading);
  });

  test('a null profile clears eligibility to empty', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);

    await cubit.load();
    cubit.setDonorProfile(profile);
    await settle();
    expect(cubit.state.eligibilityStatus, HomeSectionStatus.success);

    cubit.setDonorProfile(null);
    expect(cubit.state.eligibilityStatus, HomeSectionStatus.empty);
    expect(cubit.state.eligibility, isNull);
    expect(cubit.state.eligibilityFailure, isNull);
  });

  test('gap failure becomes offline without calling calculate', () async {
    when(
      () => getDonationGapDays(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure('offline')));

    final cubit = buildCubit();
    addTearDown(cubit.close);
    cubit.setDonorProfile(profile);
    await settle();

    await cubit.load();
    await settle();

    expect(cubit.state.eligibilityStatus, HomeSectionStatus.offline);
    expect(cubit.state.eligibility, isNull);
    expect(cubit.state.eligibilityFailure, const NetworkFailure('offline'));
    verifyNever(() => calculateEligibility(any()));
  });

  test('retryEligibility reloads the gap and recovers', () async {
    when(
      () => getDonationGapDays(any()),
    ).thenAnswer((_) async => const Left(ServerFailure(code: 'server_error')));

    final cubit = buildCubit();
    addTearDown(cubit.close);
    cubit.setDonorProfile(profile);
    await settle();
    await cubit.load();
    await settle();
    expect(cubit.state.eligibilityStatus, HomeSectionStatus.failure);

    when(
      () => getDonationGapDays(any()),
    ).thenAnswer((_) async => const Right(120));
    when(
      () => calculateEligibility(any()),
    ).thenAnswer((_) async => const Right(notEligible));

    await cubit.retryEligibility();
    await settle();

    expect(cubit.state.eligibilityStatus, HomeSectionStatus.success);
    expect(cubit.state.eligibility, notEligible);
    expect(cubit.state.eligibilityFailure, isNull);
    verify(
      () => calculateEligibility(
        CalculateEligibilityParams(
          lastDonationDate: profile.lastDonationDate,
          donationGapDays: 120,
        ),
      ),
    ).called(1);
  });

  test('eligibility calculation failure is stored', () async {
    when(
      () => calculateEligibility(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure('offline')));

    final cubit = buildCubit();
    addTearDown(cubit.close);
    cubit.setDonorProfile(profile);
    await settle();

    await cubit.load();
    await settle();

    expect(cubit.state.eligibilityStatus, HomeSectionStatus.offline);
    expect(cubit.state.eligibility, isNull);
    expect(cubit.state.eligibilityFailure, const NetworkFailure('offline'));
  });

  test('same last donation date does not recalculate eligibility', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    cubit.setDonorProfile(profile);
    await settle();
    await cubit.load();
    await settle();
    verify(() => calculateEligibility(any())).called(1);

    cubit.setDonorProfile(profile.copyWith(isAvailable: false));
    await settle();

    verifyNoMoreInteractions(calculateEligibility);
    expect(cubit.state.eligibility, eligible);
  });

  test('changed last donation date recalculates eligibility', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);
    cubit.setDonorProfile(profile);
    await settle();
    await cubit.load();
    await settle();

    final updated = profile.copyWith(
      lastDonationDate: DateTime(2026, 11, 1),
    );
    cubit.setDonorProfile(updated);
    await settle();

    verify(
      () => calculateEligibility(
        CalculateEligibilityParams(
          lastDonationDate: DateTime(2026, 11, 1),
          donationGapDays: 90,
        ),
      ),
    ).called(1);
    verifyNever(
      () => calculateEligibility(
        CalculateEligibilityParams(
          lastDonationDate: DateTime(2026, 11, 2),
          donationGapDays: 90,
        ),
      ),
    );
  });

  test('profile without last donation passes null to calculate', () async {
    final neverDonated = profile.copyWith();
    final cubit = buildCubit();
    addTearDown(cubit.close);

    await cubit.load();
    cubit.setDonorProfile(
      DonorProfile(
        bloodGroup: neverDonated.bloodGroup,
        dateOfBirth: neverDonated.dateOfBirth,
        district: neverDonated.district,
      ),
    );
    await settle();

    verify(
      () => calculateEligibility(
        const CalculateEligibilityParams(
          lastDonationDate: null,
          donationGapDays: 90,
        ),
      ),
    ).called(1);
    expect(cubit.state.eligibility, eligible);
  });

  test('reloads own requests when RequestRefreshSignal notifies', () async {
    final cubit = buildCubit();
    addTearDown(cubit.close);

    await cubit.load();
    await settle();
    clearInteractions(getMyOpenRequests);

    refreshSignal.notify();
    await settle();

    verify(() => getMyOpenRequests(any())).called(1);
  });
}
