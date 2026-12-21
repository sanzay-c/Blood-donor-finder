import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/auth/data/datasources/profile_remote_data_source.dart';
import 'package:blood_donor_finder/features/auth/data/repositories/profile_repository_impl.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockProfileRemoteDataSource extends Mock
    implements ProfileRemoteDataSource {}

void main() {
  late MockProfileRemoteDataSource remote;
  late ProfileRepositoryImpl repository;

  const profile = Profile(
    id: 'user-1',
    email: 'donor@example.com',
    fullName: 'Asha Rai',
    phone: '+9779812345678',
  );

  setUp(() {
    remote = MockProfileRemoteDataSource();
    repository = ProfileRepositoryImpl(remote);
  });

  group('getMyProfile', () {
    test('returns the profile on success', () async {
      when(() => remote.getMyProfile()).thenAnswer((_) async => profile);

      final result = await repository.getMyProfile();

      expect(result, const Right<Failure, Profile>(profile));
      verify(() => remote.getMyProfile()).called(1);
    });

    test('maps NetworkException to NetworkFailure', () async {
      when(
        () => remote.getMyProfile(),
      ).thenThrow(const NetworkException('offline'));

      final result = await repository.getMyProfile();

      expect(result, const Left<Failure, Profile>(NetworkFailure('offline')));
    });

    test('maps ServerException to ServerFailure with code', () async {
      when(() => remote.getMyProfile()).thenThrow(
        const ServerException(code: 'server_error', message: 'failed'),
      );

      final result = await repository.getMyProfile();

      expect(
        result,
        const Left<Failure, Profile>(
          ServerFailure(code: 'server_error', message: 'failed'),
        ),
      );
    });

    test('maps AuthException to AuthFailure', () async {
      when(
        () => remote.getMyProfile(),
      ).thenThrow(const AuthException('no session', 'not_allowed'));

      final result = await repository.getMyProfile();

      expect(
        result,
        const Left<Failure, Profile>(AuthFailure('no session', 'not_allowed')),
      );
    });

    test('maps unexpected exceptions to UnknownFailure', () async {
      when(() => remote.getMyProfile()).thenThrow(Exception('boom'));

      final result = await repository.getMyProfile();

      expect(result, const Left<Failure, Profile>(UnknownFailure()));
    });
  });

  group('saveMyProfile', () {
    test('returns the saved profile on success', () async {
      when(
        () =>
            remote.saveMyProfile(fullName: 'Asha Rai', phone: '+9779812345678'),
      ).thenAnswer((_) async => profile);

      final result = await repository.saveMyProfile(
        fullName: 'Asha Rai',
        phone: '+9779812345678',
      );

      expect(result, const Right<Failure, Profile>(profile));
      verify(
        () =>
            remote.saveMyProfile(fullName: 'Asha Rai', phone: '+9779812345678'),
      ).called(1);
    });

    test(
      'maps phone_taken ServerException to ServerFailure with code',
      () async {
        when(
          () => remote.saveMyProfile(
            fullName: 'Asha Rai',
            phone: '+9779812345678',
          ),
        ).thenThrow(
          const ServerException(
            code: 'phone_taken',
            message: 'duplicate phone',
          ),
        );

        final result = await repository.saveMyProfile(
          fullName: 'Asha Rai',
          phone: '+9779812345678',
        );

        expect(
          result,
          const Left<Failure, Profile>(
            ServerFailure(code: 'phone_taken', message: 'duplicate phone'),
          ),
        );
      },
    );

    test('maps ValidationException to ValidationFailure', () async {
      when(
        () =>
            remote.saveMyProfile(fullName: 'Asha Rai', phone: '+9779812345678'),
      ).thenThrow(const ValidationException('invalid phone'));

      final result = await repository.saveMyProfile(
        fullName: 'Asha Rai',
        phone: '+9779812345678',
      );

      expect(
        result,
        const Left<Failure, Profile>(ValidationFailure('invalid phone')),
      );
    });

    test('maps unexpected exceptions to UnknownFailure', () async {
      when(
        () =>
            remote.saveMyProfile(fullName: 'Asha Rai', phone: '+9779812345678'),
      ).thenThrow(Exception('boom'));

      final result = await repository.saveMyProfile(
        fullName: 'Asha Rai',
        phone: '+9779812345678',
      );

      expect(result, const Left<Failure, Profile>(UnknownFailure()));
    });
  });
}
