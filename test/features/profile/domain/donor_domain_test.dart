import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/profile/domain/constants/nepal_districts.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/district.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile_input.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/location_result.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/donor_profile_repository.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/location_service.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/get_current_location.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/get_my_donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/open_settings.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/save_donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/usecases/set_availability.dart';
import 'package:blood_donor_finder/features/profile/domain/validators/donor_validators.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockDonorProfileRepository extends Mock
    implements DonorProfileRepository {}

class MockLocationService extends Mock implements LocationService {}

void main() {
  final dateOfBirth = DateTime(2000, 5, 14);
  final lastDonation = DateTime(2026, 8, 20);
  const kathmandu = District(en: 'Kathmandu', ne: 'काठमाडौं');
  final profile = DonorProfile(
    bloodGroup: BloodGroup.oPositive,
    dateOfBirth: dateOfBirth,
    district: 'Kathmandu',
    latitude: 27.717245,
    longitude: 85.32396,
    isAvailable: true,
    lastDonationDate: lastDonation,
    verified: true,
  );

  setUpAll(() {
    registerFallbackValue(const GeoPoint(latitude: 27.72, longitude: 85.32));
    registerFallbackValue(
      DonorProfileInput(
        bloodGroup: BloodGroup.oPositive,
        dateOfBirth: dateOfBirth,
        district: 'Kathmandu',
        latitude: 27.72,
        longitude: 85.32,
        isAvailable: true,
        consent: true,
      ),
    );
  });

  group('Nepal districts', () {
    test('contains all 77 districts with unique names', () {
      expect(nepalDistricts, hasLength(77));
      expect(
        nepalDistricts.map((district) => district.en).toSet(),
        hasLength(77),
      );
      expect(
        nepalDistricts.map((district) => district.ne).toSet(),
        hasLength(77),
      );
    });

    test('finds a district by English or Nepali name', () {
      expect(findDistrictByName('kathmandu')?.ne, 'काठमाडौं');
      expect(findDistrictByName('काठमाडौं')?.en, 'Kathmandu');
      expect(findDistrictByName('  '), isNull);
      expect(findDistrictByName('Atlantis'), isNull);
    });

    test('searches districts in both languages', () {
      expect(searchDistricts('kaski').single.en, 'Kaski');
      expect(searchDistricts('कास्की').single.en, 'Kaski');
      expect(searchDistricts('  '), hasLength(77));
      expect(searchDistricts('zzz'), isEmpty);
    });

    test('matches reverse-geocoded place names to districts', () {
      expect(
        matchDistrictFromPlaceNames(['Kathmandu District', 'Bagmati Province']),
        kathmandu,
      );
      expect(matchDistrictFromPlaceNames(['काठमाडौं जिल्ला']), kathmandu);
      expect(
        matchDistrictFromPlaceNames(['Pokhara', 'Gandaki Province']),
        const District(en: 'Kaski', ne: 'कास्की'),
      );
      expect(
        matchDistrictFromPlaceNames(['Kavre']),
        const District(en: 'Kavrepalanchok', ne: 'काभ्रेपलाञ्चोक'),
      );
      expect(
        matchDistrictFromPlaceNames(['Nawalparasi East']),
        const District(en: 'Nawalpur', ne: 'नवलपुर'),
      );
      expect(
        matchDistrictFromPlaceNames(['Rukum West']),
        const District(en: 'Rukum West', ne: 'पश्चिम रुकुम'),
      );
      expect(
        matchDistrictFromPlaceNames(['Bagmati Province', null, '']),
        isNull,
      );
    });
  });

  group('BloodGroup', () {
    test('parses all eight values case-insensitively', () {
      expect(BloodGroup.values, hasLength(8));
      expect(BloodGroup.tryParse(' ab- '), BloodGroup.abNegative);
      expect(BloodGroup.tryParse('o+'), BloodGroup.oPositive);
      expect(BloodGroup.tryParse('C+'), isNull);
      expect(BloodGroup.tryParse(null), isNull);
    });
  });

  group('DonorValidators', () {
    test('calculates age and the 18+ cutoff correctly', () {
      final today = DateTime(2026, 12, 20);
      expect(
        DonorValidators.isAtLeast18(DateTime(2008, 12, 20), today: today),
        isTrue,
      );
      expect(
        DonorValidators.isAtLeast18(DateTime(2008, 12, 21), today: today),
        isFalse,
      );
      expect(
        DonorValidators.validateDateOfBirth(null),
        BackendErrorCode.invalidDate,
      );
      expect(
        DonorValidators.validateDateOfBirth(
          DateTime(2008, 12, 21),
          today: today,
        ),
        BackendErrorCode.mustBe18,
      );
      expect(
        DonorValidators.validateDateOfBirth(
          DateTime(2008, 12, 20),
          today: today,
        ),
        isNull,
      );
    });

    test('rejects future dates for birth and last donation', () {
      final today = DateTime(2026, 12, 20);
      expect(
        DonorValidators.validateDateOfBirth(
          DateTime(2026, 12, 21),
          today: today,
        ),
        BackendErrorCode.invalidDate,
      );
      expect(
        DonorValidators.validateLastDonationDate(
          DateTime(2026, 12, 21),
          today: today,
        ),
        BackendErrorCode.invalidDate,
      );
      expect(
        DonorValidators.validateLastDonationDate(
          DateTime(2026, 12, 20),
          today: today,
        ),
        isNull,
      );
      expect(DonorValidators.validateLastDonationDate(null), isNull);
    });

    test('validates district, consent, and coordinates', () {
      expect(
        DonorValidators.validateDistrict('  '),
        BackendErrorCode.districtRequired,
      );
      expect(DonorValidators.validateDistrict('Kathmandu'), isNull);
      expect(
        DonorValidators.validateConsent(false),
        BackendErrorCode.consentRequired,
      );
      expect(DonorValidators.validateConsent(true), isNull);
      expect(DonorValidators.isValidCoordinate(27.7, 85.3), isTrue);
      expect(DonorValidators.isValidCoordinate(91, 85.3), isFalse);
      expect(DonorValidators.isValidCoordinate(27.7, double.nan), isFalse);
    });

    test('rounds coordinates to two decimals without negative zero', () {
      expect(DonorValidators.roundCoordinate(27.717245), 27.72);
      expect(DonorValidators.roundCoordinate(85.32396), 85.32);
      expect(DonorValidators.roundCoordinate(-0.001), 0.0);
      expect(DonorValidators.roundCoordinate(-0.001).isNegative, isFalse);
      expect(
        DonorValidators.roundGeoPoint(
          const GeoPoint(latitude: 27.717245, longitude: 85.32396),
        ),
        const GeoPoint(latitude: 27.72, longitude: 85.32),
      );
      expect(
        () => DonorValidators.roundCoordinate(double.infinity),
        throwsArgumentError,
      );
    });

    test('ageOn uses the date of birth', () {
      expect(profile.ageOn(DateTime(2026, 5, 13)), 25);
      expect(profile.ageOn(DateTime(2026, 5, 14)), 26);
    });
  });

  group('GetMyDonorProfile', () {
    late MockDonorProfileRepository repository;
    late GetMyDonorProfile useCase;

    setUp(() {
      repository = MockDonorProfileRepository();
      useCase = GetMyDonorProfile(repository);
    });

    test('returns the profile from the repository', () async {
      when(
        () => repository.getMyDonorProfile(),
      ).thenAnswer((_) async => Right(profile));

      final result = await useCase(const NoParams());

      expect(result, Right<Failure, DonorProfile?>(profile));
    });

    test('returns null when no donor profile exists', () async {
      when(
        () => repository.getMyDonorProfile(),
      ).thenAnswer((_) async => const Right(null));

      final result = await useCase(const NoParams());

      expect(result, const Right<Failure, DonorProfile?>(null));
    });
  });

  group('SaveDonorProfile', () {
    late MockDonorProfileRepository repository;
    late SaveDonorProfile useCase;

    setUp(() {
      repository = MockDonorProfileRepository();
      useCase = SaveDonorProfile(repository);
    });

    SaveDonorProfileParams validParams({
      DateTime? dob,
      District? district,
      double latitude = 27.717245,
      double longitude = 85.32396,
      DateTime? last,
    }) {
      return SaveDonorProfileParams(
        bloodGroup: BloodGroup.oPositive,
        dateOfBirth: dob ?? dateOfBirth,
        district: district ?? kathmandu,
        latitude: latitude,
        longitude: longitude,
        isAvailable: true,
        consent: true,
        lastDonationDate: last,
      );
    }

    test('rounds coordinates, normalizes dates, and passes consent', () async {
      when(
        () => repository.saveDonorProfile(any()),
      ).thenAnswer((_) async => Right(profile));

      final result = await useCase(validParams(last: lastDonation));

      expect(result, Right<Failure, DonorProfile>(profile));
      final input =
          verify(
                () => repository.saveDonorProfile(captureAny()),
              ).captured.single
              as DonorProfileInput;
      expect(input.bloodGroup, BloodGroup.oPositive);
      expect(input.district, 'Kathmandu');
      expect(input.latitude, 27.72);
      expect(input.longitude, 85.32);
      expect(input.consent, isTrue);
      expect(input.isAvailable, isTrue);
      expect(input.dateOfBirth, DateTime(2000, 5, 14));
      expect(input.lastDonationDate, DateTime(2026, 8, 20));
    });

    test('rejects a donor under 18 without calling the repository', () async {
      final result = await useCase(
        validParams(dob: DateTime(DateTime.now().year - 10)),
      );

      expect(
        result,
        const Left<Failure, DonorProfile>(
          ValidationFailure('Invalid donor profile', BackendErrorCode.mustBe18),
        ),
      );
      verifyNever(() => repository.saveDonorProfile(any()));
    });

    test('rejects a blank district', () async {
      final result = await useCase(
        validParams(
          district: const District(en: ' ', ne: ' '),
        ),
      );

      expect(
        result,
        const Left<Failure, DonorProfile>(
          ValidationFailure(
            'Invalid donor profile',
            BackendErrorCode.districtRequired,
          ),
        ),
      );
      verifyNever(() => repository.saveDonorProfile(any()));
    });

    test('rejects invalid coordinates', () async {
      final result = await useCase(validParams(latitude: 200));

      expect(
        result,
        const Left<Failure, DonorProfile>(
          ValidationFailure(
            'Invalid donor profile',
            BackendErrorCode.invalidLocation,
          ),
        ),
      );
      verifyNever(() => repository.saveDonorProfile(any()));
    });

    test('rejects a future last donation date', () async {
      final result = await useCase(
        validParams(last: DateTime.now().add(const Duration(days: 2))),
      );

      expect(
        result,
        const Left<Failure, DonorProfile>(
          ValidationFailure(
            'Invalid donor profile',
            BackendErrorCode.invalidDate,
          ),
        ),
      );
      verifyNever(() => repository.saveDonorProfile(any()));
    });

    test('propagates repository failures', () async {
      when(() => repository.saveDonorProfile(any())).thenAnswer(
        (_) async => const Left(ServerFailure(code: 'phone_required')),
      );

      final result = await useCase(validParams());

      expect(
        result,
        const Left<Failure, DonorProfile>(
          ServerFailure(code: 'phone_required'),
        ),
      );
    });
  });

  group('SetAvailability', () {
    late MockDonorProfileRepository repository;
    late SetAvailability useCase;

    setUp(() {
      repository = MockDonorProfileRepository();
      useCase = SetAvailability(repository);
    });

    test('saves only availability with consent false', () async {
      when(
        () => repository.saveDonorProfile(any()),
      ).thenAnswer((_) async => Right(profile));

      final result = await useCase(
        SetAvailabilityParams(profile: profile, isAvailable: false),
      );

      expect(result, Right<Failure, DonorProfile>(profile));
      final input =
          verify(
                () => repository.saveDonorProfile(captureAny()),
              ).captured.single
              as DonorProfileInput;
      expect(input.isAvailable, isFalse);
      expect(input.consent, isFalse);
      expect(input.bloodGroup, profile.bloodGroup);
      expect(input.district, profile.district);
      expect(input.latitude, 27.72);
      expect(input.longitude, 85.32);
      expect(input.lastDonationDate, DateTime(2026, 8, 20));
    });

    test('rejects a profile without location', () async {
      final noLocation = DonorProfile(
        bloodGroup: BloodGroup.aPositive,
        dateOfBirth: dateOfBirth,
        district: 'Kathmandu',
      );

      final result = await useCase(
        SetAvailabilityParams(profile: noLocation, isAvailable: true),
      );

      expect(
        result,
        const Left<Failure, DonorProfile>(
          ValidationFailure(
            'Invalid donor location',
            BackendErrorCode.invalidLocation,
          ),
        ),
      );
      verifyNever(() => repository.saveDonorProfile(any()));
    });
  });

  group('GetCurrentLocation', () {
    late MockLocationService locationService;
    late GetCurrentLocation useCase;

    setUp(() {
      locationService = MockLocationService();
      useCase = GetCurrentLocation(locationService);
    });

    const rawPoint = GeoPoint(latitude: 27.717245, longitude: 85.32396);

    test('rounds coordinates and resolves the district', () async {
      when(
        () => locationService.getCurrentLocation(),
      ).thenAnswer((_) async => const Right(rawPoint));
      when(
        () => locationService.resolveDistrict(rawPoint),
      ).thenAnswer((_) async => kathmandu);

      final result = await useCase(const NoParams());

      expect(
        result,
        const Right<Failure, LocationResult>(
          LocationResult(
            point: GeoPoint(latitude: 27.72, longitude: 85.32),
            district: kathmandu,
          ),
        ),
      );
      verify(() => locationService.resolveDistrict(rawPoint)).called(1);
    });

    test('keeps the location when reverse geocoding fails', () async {
      when(
        () => locationService.getCurrentLocation(),
      ).thenAnswer((_) async => const Right(rawPoint));
      when(
        () => locationService.resolveDistrict(rawPoint),
      ).thenThrow(Exception('geocoder unavailable'));

      final result = await useCase(const NoParams());

      expect(
        result,
        const Right<Failure, LocationResult>(
          LocationResult(point: GeoPoint(latitude: 27.72, longitude: 85.32)),
        ),
      );
    });

    test('returns unavailable for out-of-range coordinates', () async {
      when(() => locationService.getCurrentLocation()).thenAnswer(
        (_) async => const Right(GeoPoint(latitude: 200, longitude: 85.32396)),
      );

      final result = await useCase(const NoParams());

      expect(
        result,
        const Left<Failure, LocationResult>(
          LocationFailure(LocationFailureReason.unavailable),
        ),
      );
      verifyNever(() => locationService.resolveDistrict(any()));
    });

    test('propagates location failures', () async {
      when(() => locationService.getCurrentLocation()).thenAnswer(
        (_) async => const Left(
          LocationFailure(LocationFailureReason.permissionDeniedForever),
        ),
      );

      final result = await useCase(const NoParams());

      expect(
        result,
        const Left<Failure, LocationResult>(
          LocationFailure(LocationFailureReason.permissionDeniedForever),
        ),
      );
      verifyNever(() => locationService.resolveDistrict(any()));
    });
  });

  group('OpenSettings', () {
    test('forwards the requested settings target', () async {
      final locationService = MockLocationService();
      final useCase = OpenSettings(locationService);
      when(
        () => locationService.openSettings(LocationSettingsTarget.app),
      ).thenAnswer((_) async => const Right(unit));

      final result = await useCase(
        const OpenSettingsParams(LocationSettingsTarget.app),
      );

      expect(result, const Right<Failure, Unit>(unit));
      verify(
        () => locationService.openSettings(LocationSettingsTarget.app),
      ).called(1);
    });
  });
}
