import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/location_service.dart';
import 'package:blood_donor_finder/features/request/data/models/create_request_rpc_params.dart';
import 'package:blood_donor_finder/features/request/domain/constants/request_constants.dart';
import 'package:blood_donor_finder/features/request/domain/entities/needed_by_preset.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_draft_validation.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:blood_donor_finder/features/request/domain/repositories/request_repository.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/create_blood_request.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/get_current_map_location.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/get_recent_hospitals.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/save_recent_hospital.dart';
import 'package:blood_donor_finder/features/request/domain/usecases/validate_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/validators/request_validators.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockRequestRepository extends Mock implements RequestRepository {}

class MockRecentHospitalsRepository extends Mock
    implements RecentHospitalsRepository {}

class MockLocationService extends Mock implements LocationService {}

void main() {
  final now = DateTime(2026, 12, 22, 10);

  NewRequestDraft validDraft() => NewRequestDraft(
    patientBloodGroup: BloodGroup.aPositive,
    units: 2,
    hospitalName: 'Bir Hospital',
    latitude: 27.7172,
    longitude: 85.324,
    neededBy: now.add(const Duration(hours: 3)),
    urgency: RequestUrgency.urgent,
    note: 'Ward 3',
  );

  setUpAll(() {
    registerFallbackValue(const NewRequestDraft());
  });

  group('RequestValidators', () {
    test('accepts a complete draft', () {
      final validation = RequestValidators.validate(validDraft(), now: now);

      expect(validation.isValid, isTrue);
      expect(validation.errors, isEmpty);
      expect(validation.firstInvalidField, isNull);
    });

    test('requires a patient blood group', () {
      final validation = RequestValidators.validate(
        validDraft().copyWith(patientBloodGroup: null),
        now: now,
      );

      expect(validation.errors, {
        RequestField.patientBloodGroup: BackendErrorCode.bloodGroupRequired,
      });
    });

    test('accepts unit boundaries and rejects values outside them', () {
      for (final units in [
        RequestConstants.minUnits,
        5,
        RequestConstants.maxUnits,
      ]) {
        expect(
          RequestValidators.validate(
            validDraft().copyWith(units: units),
            now: now,
          ).isValid,
          isTrue,
          reason: '$units units should be valid',
        );
      }
      for (final units in [-1, 0, RequestConstants.maxUnits + 1]) {
        expect(
          RequestValidators.validate(
            validDraft().copyWith(units: units),
            now: now,
          ).errors,
          {RequestField.units: BackendErrorCode.invalidUnits},
          reason: '$units units should be invalid',
        );
      }
    });

    test('requires a trimmed hospital name between 2 and 100 runes', () {
      expect(
        RequestValidators.validate(
          validDraft().copyWith(hospitalName: '   '),
          now: now,
        ).errors,
        {RequestField.hospitalName: BackendErrorCode.hospitalRequired},
      );
      expect(
        RequestValidators.validate(
          validDraft().copyWith(hospitalName: ' A '),
          now: now,
        ).errors,
        {RequestField.hospitalName: BackendErrorCode.invalidHospitalName},
      );
      expect(
        RequestValidators.validate(
          validDraft().copyWith(hospitalName: 'अ' * 101),
          now: now,
        ).errors,
        {RequestField.hospitalName: BackendErrorCode.invalidHospitalName},
      );

      for (final name in ['  Bir Hospital  ', 'अअ', 'अ' * 100]) {
        expect(
          RequestValidators.validate(
            validDraft().copyWith(hospitalName: name),
            now: now,
          ).isValid,
          isTrue,
          reason: '${name.trim().runes.length} runes should be valid',
        );
      }
    });

    test('requires both coordinates and valid ranges', () {
      for (final draft in [
        validDraft().copyWith(latitude: null),
        validDraft().copyWith(longitude: null),
        validDraft().copyWith(latitude: null, longitude: null),
      ]) {
        expect(
          RequestValidators.validate(
            draft,
            now: now,
          ).errors[RequestField.location],
          BackendErrorCode.hospitalLocationRequired,
        );
      }

      final invalidDrafts = <NewRequestDraft>[
        validDraft().copyWith(latitude: 90.0001),
        validDraft().copyWith(latitude: -90.0001),
        validDraft().copyWith(longitude: 180.0001),
        validDraft().copyWith(longitude: -180.0001),
        validDraft().copyWith(latitude: double.nan),
        validDraft().copyWith(longitude: double.negativeInfinity),
      ];

      for (final draft in invalidDrafts) {
        expect(
          RequestValidators.validate(
            draft,
            now: now,
          ).errors[RequestField.location],
          BackendErrorCode.invalidLocation,
        );
      }

      expect(
        RequestValidators.validate(
          validDraft().copyWith(latitude: 90.0, longitude: -180.0),
          now: now,
        ).isValid,
        isTrue,
      );
    });

    test('enforces the 15 minute minimum lead time', () {
      expect(
        RequestValidators.validate(
          validDraft().copyWith(neededBy: now.add(const Duration(minutes: 15))),
          now: now,
        ).isValid,
        isTrue,
      );
      expect(
        RequestValidators.validate(
          validDraft().copyWith(
            neededBy: now.add(const Duration(minutes: 14, seconds: 59)),
          ),
          now: now,
        ).errors,
        {RequestField.neededBy: BackendErrorCode.neededByTooSoon},
      );
    });

    test('enforces the 7 day maximum window', () {
      expect(
        RequestValidators.validate(
          validDraft().copyWith(neededBy: now.add(const Duration(days: 7))),
          now: now,
        ).isValid,
        isTrue,
      );
      for (final neededBy in [
        now.add(const Duration(days: 7, seconds: 1)),
        now.add(const Duration(days: 8)),
      ]) {
        expect(
          RequestValidators.validate(
            validDraft().copyWith(neededBy: neededBy),
            now: now,
          ).errors,
          {RequestField.neededBy: BackendErrorCode.neededByTooFar},
        );
      }
    });

    test('reports a missing needed-by time', () {
      expect(
        RequestValidators.validate(
          validDraft().copyWith(neededBy: null),
          now: now,
        ).errors,
        {RequestField.neededBy: BackendErrorCode.neededByRequired},
      );
    });

    test('compares UTC needed-by times against local now', () {
      final utcNow = now.toUtc();
      final draft = validDraft().copyWith(
        neededBy: utcNow.add(const Duration(hours: 1)),
      );

      expect(RequestValidators.validate(draft, now: now).isValid, isTrue);
    });

    test('measures the trimmed note in runes', () {
      expect(
        RequestValidators.validate(
          validDraft().copyWith(
            note: ' ${'अ' * RequestConstants.noteMaxLength} ',
          ),
          now: now,
        ).isValid,
        isTrue,
      );
      expect(
        RequestValidators.validate(
          validDraft().copyWith(
            note: 'अ' * (RequestConstants.noteMaxLength + 1),
          ),
          now: now,
        ).errors,
        {RequestField.note: BackendErrorCode.noteTooLong},
      );
    });

    test('collects every invalid field at once', () {
      final validation = RequestValidators.validate(
        const NewRequestDraft(units: 99),
        now: now,
      );

      expect(validation.errors.keys.toSet(), {
        RequestField.patientBloodGroup,
        RequestField.units,
        RequestField.hospitalName,
        RequestField.location,
        RequestField.neededBy,
      });
      expect(validation.firstInvalidField, RequestField.patientBloodGroup);
    });
  });

  group('RequestDraftValidation', () {
    test('exposes errors per field and the first invalid field', () {
      const validation = RequestDraftValidation({
        RequestField.units: BackendErrorCode.invalidUnits,
        RequestField.hospitalName: BackendErrorCode.hospitalRequired,
      });

      expect(
        validation.errorFor(RequestField.units),
        BackendErrorCode.invalidUnits,
      );
      expect(validation.errorFor(RequestField.location), isNull);
      expect(validation.firstInvalidField, RequestField.units);
      expect(validation.isValid, isFalse);
    });
  });

  group('NeededByPresets', () {
    test('resolves the within-three-hours preset', () {
      expect(
        NeededByPresets.resolve(NeededByPreset.within3Hours, now),
        now.add(const Duration(hours: 3)),
      );
    });

    test('resolves today at 18:00 local time', () {
      expect(
        NeededByPresets.resolve(NeededByPreset.today, now),
        DateTime(2026, 12, 22, 18),
      );
    });

    test('resolves tomorrow at 09:00 local time and rolls over months', () {
      expect(
        NeededByPresets.resolve(NeededByPreset.tomorrow, now),
        DateTime(2026, 12, 23, 9),
      );
      expect(
        NeededByPresets.resolve(
          NeededByPreset.tomorrow,
          DateTime(2026, 12, 31, 20),
        ),
        DateTime(2027, 1, 1, 9),
      );
    });

    test('leaves the custom preset unresolved', () {
      expect(NeededByPresets.resolve(NeededByPreset.custom, now), isNull);
    });
  });

  group('RequestUrgency', () {
    test('parses values case-insensitively and trims whitespace', () {
      expect(RequestUrgency.tryParse(' Normal '), RequestUrgency.normal);
      expect(RequestUrgency.tryParse('URGENT'), RequestUrgency.urgent);
      expect(RequestUrgency.tryParse('critical'), RequestUrgency.critical);
    });

    test('returns null for unknown or missing values', () {
      expect(RequestUrgency.tryParse(null), isNull);
      expect(RequestUrgency.tryParse(''), isNull);
      expect(RequestUrgency.tryParse('emergency'), isNull);
    });

    test('exposes backend values', () {
      expect(RequestUrgency.values.map((urgency) => urgency.value), [
        'normal',
        'urgent',
        'critical',
      ]);
    });
  });

  group('NewRequestDraft', () {
    test('starts clean with default values', () {
      const draft = NewRequestDraft();

      expect(draft.units, RequestConstants.initialUnits);
      expect(draft.urgency, RequestUrgency.normal);
      expect(draft.hasLocation, isFalse);
      expect(draft.isDirty, isFalse);
      expect(draft.noteLooksSensitive, isFalse);
    });

    test('detects dirty fields', () {
      expect(const NewRequestDraft(units: 2).isDirty, isTrue);
      expect(
        const NewRequestDraft(patientBloodGroup: BloodGroup.abPositive).isDirty,
        isTrue,
      );
      expect(
        const NewRequestDraft(hospitalName: ' Bir Hospital ').isDirty,
        isTrue,
      );
      expect(
        const NewRequestDraft(latitude: 27.7, longitude: 85.3).hasLocation,
        isTrue,
      );
      expect(const NewRequestDraft(neededBy: null).isDirty, isFalse);
      expect(NewRequestDraft(neededBy: DateTime(2026, 12, 22)).isDirty, isTrue);
      expect(
        const NewRequestDraft(urgency: RequestUrgency.critical).isDirty,
        isTrue,
      );
      expect(const NewRequestDraft(note: ' Ward 3 ').isDirty, isTrue);
      expect(const NewRequestDraft(note: '   ').isDirty, isFalse);
    });

    test('copyWith can clear nullable fields while preserving the rest', () {
      final draft = validDraft();
      final cleared = draft.copyWith(
        patientBloodGroup: null,
        latitude: null,
        longitude: null,
        neededBy: null,
      );

      expect(cleared.patientBloodGroup, isNull);
      expect(cleared.latitude, isNull);
      expect(cleared.longitude, isNull);
      expect(cleared.neededBy, isNull);
      expect(cleared.hospitalName, draft.hospitalName);
      expect(cleared.units, draft.units);
      expect(cleared.urgency, draft.urgency);
      expect(cleared.note, draft.note);
    });

    test('detects phone-like text in notes', () {
      for (final note in [
        'Call 9812345678',
        'Phone +977 9812345678',
        'Contact 98123-45678',
        'Landline 01-4123456',
      ]) {
        expect(
          NewRequestDraft(note: note).noteLooksSensitive,
          isTrue,
          reason: note,
        );
      }
      for (final note in ['Ward 3, bed 4', 'Near the main gate', '']) {
        expect(
          NewRequestDraft(note: note).noteLooksSensitive,
          isFalse,
          reason: note,
        );
      }
    });
  });

  group('CreateRequestRpcParams', () {
    final neededBy = DateTime(2026, 12, 22, 13, 30);

    test('builds trimmed RPC params with rounded coordinates and UTC time', () {
      final draft = NewRequestDraft(
        patientBloodGroup: BloodGroup.abNegative,
        units: 3,
        hospitalName: '  Bir Hospital  ',
        latitude: 27.123456,
        longitude: 85.987654,
        neededBy: neededBy,
        urgency: RequestUrgency.critical,
        note: '  Ward 3  ',
      );

      final params = CreateRequestRpcParams.fromDraft(draft);

      expect(params.bloodGroup, BloodGroup.abNegative);
      expect(params.units, 3);
      expect(params.hospital, 'Bir Hospital');
      expect(params.latitude, 27.123456);
      expect(params.longitude, 85.987654);
      expect(params.urgency, RequestUrgency.critical);
      expect(params.note, 'Ward 3');
      expect(params.toMap(), {
        'p_blood_group': 'AB-',
        'p_units': 3,
        'p_hospital': 'Bir Hospital',
        'p_lat': 27.12346,
        'p_lng': 85.98765,
        'p_needed_by': neededBy.toUtc().toIso8601String(),
        'p_urgency': 'critical',
        'p_note': 'Ward 3',
      });
    });

    test('sends null for an empty or whitespace note', () {
      for (final note in ['', '   ']) {
        final params = CreateRequestRpcParams.fromDraft(
          validDraft().copyWith(note: note),
        );

        expect(params.note, isNull);
        expect(params.toMap()['p_note'], isNull);
      }
    });

    test('rejects an incomplete draft', () {
      for (final draft in [
        validDraft().copyWith(patientBloodGroup: null),
        validDraft().copyWith(latitude: null),
        validDraft().copyWith(longitude: null),
        validDraft().copyWith(neededBy: null),
      ]) {
        expect(
          () => CreateRequestRpcParams.fromDraft(draft),
          throwsFormatException,
        );
      }
    });

    test('rejects non-finite coordinates when building the RPC params', () {
      for (final draft in [
        validDraft().copyWith(latitude: double.nan),
        validDraft().copyWith(latitude: double.infinity),
        validDraft().copyWith(longitude: double.negativeInfinity),
      ]) {
        expect(
          () => CreateRequestRpcParams.fromDraft(draft),
          throwsFormatException,
        );
      }
    });
  });

  group('request use cases', () {
    late MockRequestRepository requestRepository;
    late MockRecentHospitalsRepository recentRepository;
    late MockLocationService locationService;

    setUp(() {
      requestRepository = MockRequestRepository();
      recentRepository = MockRecentHospitalsRepository();
      locationService = MockLocationService();
    });

    test('CreateBloodRequest delegates the draft to the repository', () async {
      final draft = validDraft();
      when(
        () => requestRepository.createBloodRequest(any()),
      ).thenAnswer((_) async => const Right<Failure, String>('req-1'));

      final result = await CreateBloodRequest(requestRepository)(
        CreateBloodRequestParams(draft),
      );

      expect(result, const Right<Failure, String>('req-1'));
      final params =
          verify(
                () => requestRepository.createBloodRequest(captureAny()),
              ).captured.single
              as NewRequestDraft;
      expect(params, draft);
    });

    test('CreateBloodRequest forwards repository failures', () async {
      when(
        () => requestRepository.createBloodRequest(any()),
      ).thenAnswer((_) async => const Left<Failure, String>(NetworkFailure()));

      final result = await CreateBloodRequest(requestRepository)(
        CreateBloodRequestParams(validDraft()),
      );

      expect(result, const Left<Failure, String>(NetworkFailure()));
    });

    test('ValidateRequestDraft validates against the supplied now', () async {
      final result = await const ValidateRequestDraft()(
        ValidateRequestDraftParams(
          draft: validDraft().copyWith(
            neededBy: now.add(const Duration(minutes: 10)),
          ),
          now: now,
        ),
      );

      expect(
        result,
        const Right<Failure, RequestDraftValidation>(
          RequestDraftValidation({
            RequestField.neededBy: BackendErrorCode.neededByTooSoon,
          }),
        ),
      );
    });

    test('GetRecentHospitals delegates to the repository', () async {
      when(
        () => recentRepository.getRecentHospitals(),
      ).thenAnswer((_) async => const Right<Failure, List<String>>(['Bir']));

      final result = await GetRecentHospitals(recentRepository)(
        const NoParams(),
      );

      expect(result, const Right<Failure, List<String>>(['Bir']));
    });

    test('SaveRecentHospital delegates the trimmed name', () async {
      when(
        () => recentRepository.saveRecentHospital(any()),
      ).thenAnswer((_) async => const Right(unit));

      final result = await SaveRecentHospital(recentRepository)(
        const SaveRecentHospitalParams('Bir Hospital'),
      );

      expect(result, const Right<Failure, Unit>(unit));
      verify(
        () => recentRepository.saveRecentHospital('Bir Hospital'),
      ).called(1);
    });

    test('GetCurrentMapLocation returns an unrounded valid point', () async {
      const point = GeoPoint(latitude: 27.717249, longitude: 85.324049);
      when(
        () => locationService.getCurrentLocation(),
      ).thenAnswer((_) async => const Right(point));

      final result = await GetCurrentMapLocation(locationService)(
        const NoParams(),
      );

      expect(result, const Right<Failure, GeoPoint>(point));
    });

    test('GetCurrentMapLocation rejects out-of-range coordinates', () async {
      for (final point in const [
        GeoPoint(latitude: 91, longitude: 85),
        GeoPoint(latitude: 27, longitude: -181),
        GeoPoint(latitude: double.nan, longitude: 85),
        GeoPoint(latitude: 27, longitude: double.infinity),
      ]) {
        when(
          () => locationService.getCurrentLocation(),
        ).thenAnswer((_) async => Right(point));

        final result = await GetCurrentMapLocation(locationService)(
          const NoParams(),
        );

        expect(
          result,
          const Left<Failure, GeoPoint>(
            LocationFailure(LocationFailureReason.unavailable),
          ),
        );
      }
    });

    test('GetCurrentMapLocation forwards location failures', () async {
      const failure = LocationFailure(LocationFailureReason.permissionDenied);
      when(
        () => locationService.getCurrentLocation(),
      ).thenAnswer((_) async => const Left(failure));

      final result = await GetCurrentMapLocation(locationService)(
        const NoParams(),
      );

      expect(result, const Left<Failure, GeoPoint>(failure));
    });
  });
}
