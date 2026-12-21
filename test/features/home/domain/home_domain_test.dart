import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/home/domain/entities/blood_compatibility.dart';
import 'package:blood_donor_finder/features/home/domain/entities/my_open_request.dart';
import 'package:blood_donor_finder/features/home/domain/entities/nearby_filter.dart';
import 'package:blood_donor_finder/features/home/domain/entities/nearby_request.dart';
import 'package:blood_donor_finder/features/home/domain/repositories/home_repository.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/calculate_eligibility.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/get_donation_gap_days.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/get_my_display_name.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/get_my_open_requests.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/get_nearby_requests.dart';
import 'package:blood_donor_finder/features/home/domain/usecases/is_compatible.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockHomeRepository extends Mock implements HomeRepository {}

void main() {
  late MockHomeRepository repository;

  setUp(() {
    repository = MockHomeRepository();
  });

  group('BloodCompatibility', () {
    const expected = <BloodGroup, Set<BloodGroup>>{
      BloodGroup.oNegative: {
        BloodGroup.oNegative,
        BloodGroup.oPositive,
        BloodGroup.aNegative,
        BloodGroup.aPositive,
        BloodGroup.bNegative,
        BloodGroup.bPositive,
        BloodGroup.abNegative,
        BloodGroup.abPositive,
      },
      BloodGroup.oPositive: {
        BloodGroup.oPositive,
        BloodGroup.aPositive,
        BloodGroup.bPositive,
        BloodGroup.abPositive,
      },
      BloodGroup.aNegative: {
        BloodGroup.aNegative,
        BloodGroup.aPositive,
        BloodGroup.abNegative,
        BloodGroup.abPositive,
      },
      BloodGroup.aPositive: {BloodGroup.aPositive, BloodGroup.abPositive},
      BloodGroup.bNegative: {
        BloodGroup.bNegative,
        BloodGroup.bPositive,
        BloodGroup.abNegative,
        BloodGroup.abPositive,
      },
      BloodGroup.bPositive: {BloodGroup.bPositive, BloodGroup.abPositive},
      BloodGroup.abNegative: {BloodGroup.abNegative, BloodGroup.abPositive},
      BloodGroup.abPositive: {BloodGroup.abPositive},
    };

    test('matches all 64 donor/patient combinations', () {
      for (final donor in BloodGroup.values) {
        for (final patient in BloodGroup.values) {
          final shouldMatch = expected[donor]!.contains(patient);
          expect(
            BloodCompatibility.canDonate(donor, patient),
            shouldMatch,
            reason: 'donor ${donor.value} -> patient ${patient.value}',
          );
        }
      }
    });

    test('O negative is the universal donor and AB positive the universal recipient',
        () {
      expect(
        BloodCompatibility.patientGroupsFor(BloodGroup.oNegative),
        BloodGroup.values.toSet(),
      );
      expect(
        BloodCompatibility.patientGroupsFor(BloodGroup.abPositive),
        {BloodGroup.abPositive},
      );
      for (final donor in BloodGroup.values) {
        expect(
          BloodCompatibility.canDonate(donor, BloodGroup.abPositive),
          isTrue,
        );
      }
      expect(
        BloodCompatibility.canDonate(
          BloodGroup.oNegative,
          BloodGroup.aPositive,
        ),
        isTrue,
      );
      expect(
        BloodCompatibility.canDonate(
          BloodGroup.abPositive,
          BloodGroup.oNegative,
        ),
        isFalse,
      );
    });

    test('IsCompatible returns the table result as Right', () async {
      final compatible = await const IsCompatible()(
        const IsCompatibleParams(
          donor: BloodGroup.oNegative,
          patient: BloodGroup.aPositive,
        ),
      );
      final incompatible = await const IsCompatible()(
        const IsCompatibleParams(
          donor: BloodGroup.aPositive,
          patient: BloodGroup.bPositive,
        ),
      );

      expect(compatible, const Right<Failure, bool>(true));
      expect(incompatible, const Right<Failure, bool>(false));
    });
  });

  group('CalculateEligibility', () {
    test('without a last donation the donor can donate now', () async {
      final result = await const CalculateEligibility()(
        CalculateEligibilityParams(
          lastDonationDate: null,
          donationGapDays: 90,
          today: DateTime(2026, 12, 21),
        ),
      );

      expect(result.isRight(), isTrue);
      final eligibility = result.getOrElse((_) => throw StateError('left'));
      expect(eligibility.canDonateNow, isTrue);
      expect(eligibility.daysRemaining, 0);
      expect(eligibility.nextEligibleDate, isNull);
    });

    test('last donation 90 days ago is eligible on the boundary day', () async {
      final result = await const CalculateEligibility()(
        CalculateEligibilityParams(
          lastDonationDate: DateTime(2026, 1, 1),
          donationGapDays: 90,
          today: DateTime(2026, 4, 1),
        ),
      );
      final eligibility = result.getOrElse((_) => throw StateError('left'));

      expect(eligibility.canDonateNow, isTrue);
      expect(eligibility.daysRemaining, 0);
      expect(eligibility.nextEligibleDate, DateTime(2026, 4, 1));
    });

    test('one day before the gap ends is not eligible', () async {
      final result = await const CalculateEligibility()(
        CalculateEligibilityParams(
          lastDonationDate: DateTime(2026, 1, 1),
          donationGapDays: 90,
          today: DateTime(2026, 3, 31),
        ),
      );
      final eligibility = result.getOrElse((_) => throw StateError('left'));

      expect(eligibility.canDonateNow, isFalse);
      expect(eligibility.daysRemaining, 1);
      expect(eligibility.nextEligibleDate, DateTime(2026, 4, 1));
    });

    test('time-of-day components are ignored', () async {
      final result = await const CalculateEligibility()(
        CalculateEligibilityParams(
          lastDonationDate: DateTime(2026, 1, 1, 23, 59),
          donationGapDays: 90,
          today: DateTime(2026, 3, 31, 0, 1),
        ),
      );
      final eligibility = result.getOrElse((_) => throw StateError('left'));

      expect(eligibility.daysRemaining, 1);
      expect(eligibility.canDonateNow, isFalse);
    });

    test('negative gap is clamped to zero', () async {
      final result = await const CalculateEligibility()(
        CalculateEligibilityParams(
          lastDonationDate: DateTime(2026, 5, 10, 18),
          donationGapDays: -5,
          today: DateTime(2026, 5, 10, 7),
        ),
      );
      final eligibility = result.getOrElse((_) => throw StateError('left'));

      expect(eligibility.canDonateNow, isTrue);
      expect(eligibility.daysRemaining, 0);
      expect(eligibility.nextEligibleDate, DateTime(2026, 5, 10));
    });

    test('future last donation date waits until the gap passes', () async {
      final result = await const CalculateEligibility()(
        CalculateEligibilityParams(
          lastDonationDate: DateTime(2026, 6, 10),
          donationGapDays: 90,
          today: DateTime(2026, 6, 1),
        ),
      );
      final eligibility = result.getOrElse((_) => throw StateError('left'));

      expect(eligibility.canDonateNow, isFalse);
      expect(eligibility.daysRemaining, 99);
    });
  });

  group('applyNearbyFilter', () {
    NearbyRequest request(String id, RequestUrgency urgency) => NearbyRequest(
      id: id,
      patientBloodGroup: BloodGroup.oPositive,
      hospitalName: 'Hospital',
      urgency: urgency,
      neededBy: DateTime(2026, 12, 22),
      distanceKm: 1.5,
    );

    final requests = [
      request('normal', RequestUrgency.normal),
      request('urgent', RequestUrgency.urgent),
      request('critical', RequestUrgency.critical),
    ];

    test('all returns every request in order', () {
      final visible = applyNearbyFilter(
        requests: requests,
        filter: NearbyFilter.all,
        compatibleRequestIds: const {'urgent'},
      );

      expect(visible.map((r) => r.id), ['normal', 'urgent', 'critical']);
    });

    test('urgentOrCritical keeps only urgent values', () {
      final visible = applyNearbyFilter(
        requests: requests,
        filter: NearbyFilter.urgentOrCritical,
        compatibleRequestIds: const {},
      );

      expect(visible.map((r) => r.id), ['urgent', 'critical']);
    });

    test('canDonateTo keeps only precomputed compatible ids', () {
      final visible = applyNearbyFilter(
        requests: requests,
        filter: NearbyFilter.canDonateTo,
        compatibleRequestIds: const {'normal', 'critical', 'missing'},
      );

      expect(visible.map((r) => r.id), ['normal', 'critical']);
    });

    test('returns an unmodifiable list for every filter', () {
      for (final filter in NearbyFilter.values) {
        final visible = applyNearbyFilter(
          requests: requests,
          filter: filter,
          compatibleRequestIds: const {'normal'},
        );
        expect(() => visible.add(requests.first), throwsUnsupportedError);
      }
    });
  });

  group('GetNearbyRequests', () {
    late GetNearbyRequests useCase;

    setUp(() {
      useCase = GetNearbyRequests(repository);
    });

    test('rejects invalid coordinates without calling the repository', () async {
      for (final point in [
        (91.0, 85.0),
        (27.7, 181.0),
        (double.nan, 85.0),
      ]) {
        final result = await useCase(
          GetNearbyRequestsParams(
            latitude: point.$1,
            longitude: point.$2,
            radiusKm: 25,
          ),
        );

        final failure = result.fold<Failure?>((value) => value, (_) => null);
        expect(failure, isA<ValidationFailure>());
        expect(
          (failure! as ValidationFailure).code,
          BackendErrorCode.invalidLocation,
        );
      }
      verifyNever(
        () => repository.getNearbyRequests(
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
          radiusKm: any(named: 'radiusKm'),
        ),
      );
    });

    test('rejects radius outside 1..50', () async {
      for (final radius in [0, -1, 51]) {
        final result = await useCase(
          GetNearbyRequestsParams(
            latitude: 27.72,
            longitude: 85.32,
            radiusKm: radius,
          ),
        );

        final failure = result.fold<Failure?>((value) => value, (_) => null);
        expect(failure, isA<ValidationFailure>());
        expect(
          (failure! as ValidationFailure).code,
          BackendErrorCode.invalidLocation,
        );
      }
      verifyNever(
        () => repository.getNearbyRequests(
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
          radiusKm: any(named: 'radiusKm'),
        ),
      );
    });

    test('delegates valid coordinates and radius to the repository', () async {
      final requests = [
        NearbyRequest(
          id: 'r1',
          patientBloodGroup: BloodGroup.aPositive,
          hospitalName: 'Teaching Hospital',
          urgency: RequestUrgency.urgent,
          neededBy: DateTime(2026, 12, 22),
          distanceKm: 4.2,
        ),
      ];
      when(
        () => repository.getNearbyRequests(
          latitude: 27.72,
          longitude: 85.32,
          radiusKm: 25,
        ),
      ).thenAnswer((_) async => Right(requests));

      final result = await useCase(
        const GetNearbyRequestsParams(
          latitude: 27.72,
          longitude: 85.32,
          radiusKm: 25,
        ),
      );

      expect(result.isRight(), isTrue);
      expect(
        result.getOrElse((_) => throw StateError('left')),
        requests,
      );
      verify(
        () => repository.getNearbyRequests(
          latitude: 27.72,
          longitude: 85.32,
          radiusKm: 25,
        ),
      ).called(1);
    });

    test('propagates repository failures', () async {
      when(
        () => repository.getNearbyRequests(
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
          radiusKm: any(named: 'radiusKm'),
        ),
      ).thenAnswer((_) async => const Left(NetworkFailure('offline')));

      final result = await useCase(
        const GetNearbyRequestsParams(
          latitude: 27.72,
          longitude: 85.32,
          radiusKm: 10,
        ),
      );

      expect(result, const Left<Failure, List<NearbyRequest>>(
        NetworkFailure('offline'),
      ));
    });
  });

  test('GetMyOpenRequests delegates and propagates failures', () async {
    final useCase = GetMyOpenRequests(repository);
    final requests = [
      MyOpenRequest(
        id: 'r1',
        patientBloodGroup: BloodGroup.bNegative,
        units: 2,
        hospitalName: 'Bir Hospital',
        neededBy: DateTime(2026, 12, 23),
      ),
    ];
    when(
      () => repository.getMyOpenRequests(),
    ).thenAnswer((_) async => Right(requests));

    final result = await useCase(const NoParams());
    expect(result.isRight(), isTrue);
    expect(result.getOrElse((_) => throw StateError('left')), requests);

    when(
      () => repository.getMyOpenRequests(),
    ).thenAnswer((_) async => const Left(ServerFailure(code: 'server_error')));
    final failed = await useCase(const NoParams());
    expect(failed.isLeft(), isTrue);
  });

  test('GetDonationGapDays delegates and propagates failures', () async {
    final useCase = GetDonationGapDays(repository);
    when(
      () => repository.getDonationGapDays(),
    ).thenAnswer((_) async => const Right(90));

    expect(await useCase(const NoParams()), const Right<Failure, int>(90));

    when(
      () => repository.getDonationGapDays(),
    ).thenAnswer((_) async => const Left(UnknownFailure()));
    expect((await useCase(const NoParams())).isLeft(), isTrue);
  });

  test('GetMyDisplayName delegates and propagates failures', () async {
    final useCase = GetMyDisplayName(repository);
    when(
      () => repository.getMyDisplayName(),
    ).thenAnswer((_) async => const Right('Asha Rai'));

    expect(
      await useCase(const NoParams()),
      const Right<Failure, String>('Asha Rai'),
    );

    when(
      () => repository.getMyDisplayName(),
    ).thenAnswer((_) async => const Left(NetworkFailure()));
    expect((await useCase(const NoParams())).isLeft(), isTrue);
  });
}
