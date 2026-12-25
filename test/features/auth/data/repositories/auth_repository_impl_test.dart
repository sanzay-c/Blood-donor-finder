import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:blood_donor_finder/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/app_user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

void main() {
  late MockAuthRemoteDataSource remote;
  late AuthRepositoryImpl repository;

  const user = AppUser(id: 'user-1', email: 'donor@example.com');

  setUp(() {
    remote = MockAuthRemoteDataSource();
    repository = AuthRepositoryImpl(remote);
  });

  group('sendEmailOtp', () {
    test('returns unit on success', () async {
      when(
        () => remote.sendEmailOtp('donor@example.com', shouldCreateUser: true),
      ).thenAnswer((_) async {});

      final result = await repository.sendEmailOtp('donor@example.com');

      expect(result.isRight(), isTrue);
      verify(
        () => remote.sendEmailOtp('donor@example.com', shouldCreateUser: true),
      ).called(1);
    });

    test('maps NetworkException to NetworkFailure', () async {
      when(
        () => remote.sendEmailOtp(
          any(),
          shouldCreateUser: any(named: 'shouldCreateUser'),
        ),
      ).thenThrow(const NetworkException('offline'));

      final result = await repository.sendEmailOtp('donor@example.com');

      expect(result, const Left<Failure, Unit>(NetworkFailure('offline')));
    });

    test('maps AuthException to AuthFailure with code', () async {
      when(
        () => remote.sendEmailOtp(
          any(),
          shouldCreateUser: any(named: 'shouldCreateUser'),
        ),
      ).thenThrow(const AuthException('rate limited', 'too_many_requests'));

      final result = await repository.sendEmailOtp('donor@example.com');

      expect(
        result,
        const Left<Failure, Unit>(
          AuthFailure('rate limited', 'too_many_requests'),
        ),
      );
    });

    test('maps ValidationException to ValidationFailure', () async {
      when(
        () => remote.sendEmailOtp(
          any(),
          shouldCreateUser: any(named: 'shouldCreateUser'),
        ),
      ).thenThrow(const ValidationException('invalid email'));

      final result = await repository.sendEmailOtp('donor@example.com');

      expect(
        result,
        const Left<Failure, Unit>(ValidationFailure('invalid email')),
      );
    });

    test('maps ServerException to ServerFailure with code', () async {
      when(
        () => remote.sendEmailOtp(
          any(),
          shouldCreateUser: any(named: 'shouldCreateUser'),
        ),
      ).thenThrow(const ServerException(code: 'phone_taken', message: 'taken'));

      final result = await repository.sendEmailOtp('donor@example.com');

      expect(
        result,
        const Left<Failure, Unit>(
          ServerFailure(code: 'phone_taken', message: 'taken'),
        ),
      );
    });

    test('maps CacheException to UnknownFailure', () async {
      when(
        () => remote.sendEmailOtp(
          any(),
          shouldCreateUser: any(named: 'shouldCreateUser'),
        ),
      ).thenThrow(const CacheException('cache error'));

      final result = await repository.sendEmailOtp('donor@example.com');

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure, isA<UnknownFailure>()),
        (_) => fail('Expected a failure'),
      );
    });

    test('maps unexpected exceptions to UnknownFailure', () async {
      when(
        () => remote.sendEmailOtp(
          any(),
          shouldCreateUser: any(named: 'shouldCreateUser'),
        ),
      ).thenThrow(Exception('boom'));

      final result = await repository.sendEmailOtp('donor@example.com');

      expect(result, const Left<Failure, Unit>(UnknownFailure()));
    });
  });

  group('verifyEmailOtp', () {
    test('returns the user on success', () async {
      when(
        () =>
            remote.verifyEmailOtp(email: 'donor@example.com', token: '123456'),
      ).thenAnswer((_) async => user);

      final result = await repository.verifyEmailOtp(
        email: 'donor@example.com',
        token: '123456',
      );

      expect(result, const Right<Failure, AppUser>(user));
    });

    test('maps AuthException to AuthFailure with code', () async {
      when(
        () =>
            remote.verifyEmailOtp(email: 'donor@example.com', token: '000000'),
      ).thenThrow(const AuthException('expired', 'otp_expired'));

      final result = await repository.verifyEmailOtp(
        email: 'donor@example.com',
        token: '000000',
      );

      expect(
        result,
        const Left<Failure, AppUser>(AuthFailure('expired', 'otp_expired')),
      );
    });
  });

  group('signOut', () {
    test('returns unit on success', () async {
      when(() => remote.signOut()).thenAnswer((_) async {});

      final result = await repository.signOut();

      expect(result.isRight(), isTrue);
      verify(() => remote.signOut()).called(1);
    });

    test('maps failures', () async {
      when(
        () => remote.signOut(),
      ).thenThrow(const AuthException('could not sign out'));

      final result = await repository.signOut();

      expect(result.isLeft(), isTrue);
    });
  });

  group('watchAuthState', () {
    test('forwards the remote stream', () async {
      when(
        () => remote.watchAuthState(),
      ).thenAnswer((_) => Stream.fromIterable([user, null]));

      await expectLater(
        repository.watchAuthState(),
        emitsInOrder([user, null]),
      );
    });
  });

  group('currentUser', () {
    test('returns the persisted user', () async {
      when(() => remote.currentUser()).thenReturn(user);

      final result = await repository.currentUser();

      expect(result, const Right<Failure, AppUser?>(user));
    });

    test('returns null when signed out', () async {
      when(() => remote.currentUser()).thenReturn(null);

      final result = await repository.currentUser();

      expect(result, const Right<Failure, AppUser?>(null));
    });

    test('maps exceptions', () async {
      when(
        () => remote.currentUser(),
      ).thenThrow(const AuthException('no session'));

      final result = await repository.currentUser();

      expect(result.isLeft(), isTrue);
    });
  });
}
