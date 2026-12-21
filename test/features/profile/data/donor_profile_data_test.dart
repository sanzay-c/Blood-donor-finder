import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/profile/data/datasources/donor_profile_remote_data_source.dart';
import 'package:blood_donor_finder/features/profile/data/dev/dev_dummy_donor_profile_repository.dart';
import 'package:blood_donor_finder/features/profile/data/models/donor_profile_model.dart';
import 'package:blood_donor_finder/features/profile/data/repositories/donor_profile_repository_impl.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;

class MockDonorProfileRemoteDataSource extends Mock
    implements DonorProfileRemoteDataSource {}

void main() {
  final row = <String, dynamic>{
    'blood_group': 'O+',
    'date_of_birth': '2000-05-14',
    'district': 'Kathmandu',
    'lat': 27.72,
    'lng': 85.32,
    'is_available': true,
    'last_donation_date': '2026-08-20',
    'verified': true,
  };
  final profile = DonorProfile(
    bloodGroup: BloodGroup.oPositive,
    dateOfBirth: DateTime(2000, 5, 14),
    district: 'Kathmandu',
    latitude: 27.72,
    longitude: 85.32,
    isAvailable: true,
    lastDonationDate: DateTime(2026, 8, 20),
    verified: true,
  );
  final input = DonorProfileInput(
    bloodGroup: BloodGroup.oPositive,
    dateOfBirth: DateTime(2000, 5, 14),
    district: 'Kathmandu',
    latitude: 27.72,
    longitude: 85.32,
    isAvailable: true,
    consent: true,
    lastDonationDate: DateTime(2026, 8, 20),
  );

  group('DonorProfileModel', () {
    test('parses a full RPC row', () {
      final model = DonorProfileModel.fromJson(row);

      expect(model.toEntity(), profile);
    });

    test('parses nullable fields and defaults', () {
      final model = DonorProfileModel.fromJson({
        'blood_group': 'A-',
        'date_of_birth': '1999-01-02',
        'district': 'Kaski',
        'lat': null,
        'lng': null,
        'is_available': null,
        'last_donation_date': null,
        'verified': null,
      });

      final entity = model.toEntity();
      expect(entity.bloodGroup, BloodGroup.aNegative);
      expect(entity.dateOfBirth, DateTime(1999, 1, 2));
      expect(entity.district, 'Kaski');
      expect(entity.latitude, isNull);
      expect(entity.longitude, isNull);
      expect(entity.isAvailable, isTrue);
      expect(entity.lastDonationDate, isNull);
      expect(entity.verified, isFalse);
    });

    test('accepts numeric strings and string booleans', () {
      final model = DonorProfileModel.fromJson({
        'blood_group': 'AB+',
        'date_of_birth': '2000-05-14',
        'district': 'Lalitpur',
        'lat': '27.67',
        'lng': '85.32',
        'is_available': 'false',
        'verified': 'true',
      });

      expect(model.latitude, 27.67);
      expect(model.longitude, 85.32);
      expect(model.isAvailable, isFalse);
      expect(model.verified, isTrue);
    });

    test('handles list, map, empty list, and null RPC results', () {
      expect(DonorProfileModel.fromRpcResult(null), isNull);
      expect(DonorProfileModel.fromRpcResult(<dynamic>[]), isNull);
      expect(DonorProfileModel.fromRpcResult([row])?.toEntity(), profile);
      expect(DonorProfileModel.fromRpcResult(row)?.toEntity(), profile);
    });

    test('throws FormatException for malformed rows', () {
      expect(
        () => DonorProfileModel.fromJson({...row, 'blood_group': 'C+'}),
        throwsFormatException,
      );
      expect(
        () =>
            DonorProfileModel.fromJson({...row, 'date_of_birth': 'not-a-date'}),
        throwsFormatException,
      );
      expect(
        () => DonorProfileModel.fromJson({...row, 'district': '  '}),
        throwsFormatException,
      );
      expect(() => DonorProfileModel.fromRpcResult([1]), throwsFormatException);
      expect(
        () => DonorProfileModel.fromRpcResult('unexpected'),
        throwsFormatException,
      );
    });
  });

  group('mapDonorPostgrestException', () {
    test('maps backend code messages to ServerException codes', () {
      final exception = mapDonorPostgrestException(
        const PostgrestException(message: 'must_be_18', code: 'P0001'),
      );

      expect(
        exception,
        isA<ServerException>().having(
          (e) => e.code,
          'code',
          BackendErrorCode.mustBe18,
        ),
      );
    });

    test('maps all F03 backend error messages', () {
      for (final code in [
        BackendErrorCode.phoneRequired,
        BackendErrorCode.mustBe18,
        BackendErrorCode.consentRequired,
        BackendErrorCode.invalidLocation,
        BackendErrorCode.invalidDate,
        BackendErrorCode.districtRequired,
        BackendErrorCode.notAuthenticated,
      ]) {
        final exception = mapDonorPostgrestException(
          PostgrestException(message: code, code: 'P0001'),
        );
        expect(
          exception,
          isA<ServerException>().having((e) => e.code, 'code', code),
        );
      }
    });

    test('maps network messages to NetworkException', () {
      final exception = mapDonorPostgrestException(
        const PostgrestException(
          message: 'SocketException: Failed host lookup',
        ),
      );

      expect(exception, isA<NetworkException>());
    });

    test('maps permission and JWT codes', () {
      expect(
        mapDonorPostgrestException(
          const PostgrestException(message: 'denied', code: '42501'),
        ),
        isA<ServerException>().having(
          (e) => e.code,
          'code',
          BackendErrorCode.notAllowed,
        ),
      );
      expect(
        mapDonorPostgrestException(
          const PostgrestException(message: 'expired', code: 'PGRST301'),
        ),
        isA<ServerException>().having(
          (e) => e.code,
          'code',
          BackendErrorCode.notAuthenticated,
        ),
      );
    });

    test('keeps unknown codes as server errors', () {
      expect(
        mapDonorPostgrestException(
          const PostgrestException(message: 'unexpected', code: 'XX000'),
        ),
        isA<ServerException>().having((e) => e.code, 'code', 'XX000'),
      );
      expect(
        mapDonorPostgrestException(
          const PostgrestException(message: 'unexpected'),
        ),
        isA<ServerException>().having((e) => e.code, 'code', 'server_error'),
      );
    });
  });

  group('DonorProfileRepositoryImpl', () {
    late MockDonorProfileRemoteDataSource remote;
    late DonorProfileRepositoryImpl repository;

    setUp(() {
      remote = MockDonorProfileRemoteDataSource();
      repository = DonorProfileRepositoryImpl(remote);
    });

    test('returns the donor profile on success', () async {
      when(() => remote.getMyDonorProfile()).thenAnswer((_) async => profile);

      final result = await repository.getMyDonorProfile();

      expect(result, Right<Failure, DonorProfile?>(profile));
    });

    test('returns null when no donor profile exists', () async {
      when(() => remote.getMyDonorProfile()).thenAnswer((_) async => null);

      final result = await repository.getMyDonorProfile();

      expect(result, const Right<Failure, DonorProfile?>(null));
    });

    test('maps exceptions to failures', () async {
      when(
        () => remote.getMyDonorProfile(),
      ).thenThrow(const NetworkException('offline'));
      expect(
        await repository.getMyDonorProfile(),
        const Left<Failure, DonorProfile?>(NetworkFailure('offline')),
      );

      when(() => remote.getMyDonorProfile()).thenThrow(
        const AuthException('no session', BackendErrorCode.notAuthenticated),
      );
      expect(
        await repository.getMyDonorProfile(),
        const Left<Failure, DonorProfile?>(
          AuthFailure('no session', BackendErrorCode.notAuthenticated),
        ),
      );

      when(
        () => remote.getMyDonorProfile(),
      ).thenThrow(const ServerException(code: BackendErrorCode.mustBe18));
      expect(
        await repository.getMyDonorProfile(),
        const Left<Failure, DonorProfile?>(
          ServerFailure(code: BackendErrorCode.mustBe18),
        ),
      );

      when(
        () => remote.getMyDonorProfile(),
      ).thenThrow(const ValidationException('invalid'));
      expect(
        await repository.getMyDonorProfile(),
        const Left<Failure, DonorProfile?>(ValidationFailure('invalid')),
      );

      when(() => remote.getMyDonorProfile()).thenThrow(Exception('boom'));
      expect(
        await repository.getMyDonorProfile(),
        const Left<Failure, DonorProfile?>(UnknownFailure()),
      );
    });

    test('returns the saved profile on success', () async {
      when(
        () => remote.saveDonorProfile(input),
      ).thenAnswer((_) async => profile);

      final result = await repository.saveDonorProfile(input);

      expect(result, Right<Failure, DonorProfile>(profile));
      verify(() => remote.saveDonorProfile(input)).called(1);
    });

    test('maps save failures', () async {
      when(() => remote.saveDonorProfile(input)).thenThrow(
        const ServerException(code: BackendErrorCode.consentRequired),
      );

      final result = await repository.saveDonorProfile(input);

      expect(
        result,
        const Left<Failure, DonorProfile>(
          ServerFailure(code: BackendErrorCode.consentRequired),
        ),
      );
    });
  });

  group('DevDummyDonorProfileRepository', () {
    test('starts empty, saves in memory, and updates availability', () async {
      final repository = DevDummyDonorProfileRepository();

      expect(
        await repository.getMyDonorProfile(),
        const Right<Failure, DonorProfile?>(null),
      );

      final saved = await repository.saveDonorProfile(input);
      expect(
        saved,
        Right<Failure, DonorProfile>(
          DonorProfile(
            bloodGroup: profile.bloodGroup,
            dateOfBirth: profile.dateOfBirth,
            district: profile.district,
            latitude: profile.latitude,
            longitude: profile.longitude,
            isAvailable: profile.isAvailable,
            lastDonationDate: profile.lastDonationDate,
            verified: false,
          ),
        ),
      );

      final toggled = await repository.saveDonorProfile(
        DonorProfileInput(
          bloodGroup: input.bloodGroup,
          dateOfBirth: input.dateOfBirth,
          district: input.district,
          latitude: input.latitude,
          longitude: input.longitude,
          isAvailable: false,
          consent: false,
          lastDonationDate: input.lastDonationDate,
        ),
      );
      expect(toggled.isRight(), isTrue);
      final stored = (await repository.getMyDonorProfile()).toNullable();
      expect(stored?.isAvailable, isFalse);
    });
  });
}
