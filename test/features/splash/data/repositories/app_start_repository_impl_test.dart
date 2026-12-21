import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/splash/data/datasources/app_start_local_datasource.dart';
import 'package:blood_donor_finder/features/splash/data/datasources/auth_session_datasource.dart';
import 'package:blood_donor_finder/features/splash/data/repositories/app_start_repository_impl.dart';
import 'package:blood_donor_finder/features/splash/domain/entities/app_start_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAppStartLocalDataSource extends Mock
    implements AppStartLocalDataSource {}

class MockAuthSessionDataSource extends Mock implements AuthSessionDataSource {}

void main() {
  late MockAppStartLocalDataSource local;
  late MockAuthSessionDataSource auth;
  late AppStartRepositoryImpl repository;

  setUp(() {
    local = MockAppStartLocalDataSource();
    auth = MockAuthSessionDataSource();
    repository = AppStartRepositoryImpl(local, auth);
  });

  group('getAppStartState', () {
    test('combines local flags and auth session state', () async {
      when(() => local.isLanguageChosen()).thenAnswer((_) async => true);
      when(() => local.isOnboardingSeen()).thenAnswer((_) async => false);
      when(() => auth.hasActiveSession()).thenAnswer((_) async => true);

      final result = await repository.getAppStartState();

      final value = result.fold<AppStartState?>((_) => null, (state) => state);
      expect(
        value,
        const AppStartState(
          languageChosen: true,
          onboardingSeen: false,
          hasSession: true,
        ),
      );
    });

    test('maps AuthException to AuthFailure', () async {
      when(() => local.isLanguageChosen()).thenAnswer((_) async => true);
      when(() => local.isOnboardingSeen()).thenAnswer((_) async => true);
      when(
        () => auth.hasActiveSession(),
      ).thenThrow(const AuthException('session failed'));

      final result = await repository.getAppStartState();

      final failure = result.fold<Failure?>((failure) => failure, (_) => null);
      expect(failure, isA<AuthFailure>());
      expect((failure as AuthFailure).code, isNull);
    });

    test('keeps the auth error code on AuthFailure', () async {
      when(() => local.isLanguageChosen()).thenAnswer((_) async => true);
      when(() => local.isOnboardingSeen()).thenAnswer((_) async => true);
      when(
        () => auth.hasActiveSession(),
      ).thenThrow(const AuthException('session failed', 'otp_expired'));

      final result = await repository.getAppStartState();

      final failure = result.fold<AuthFailure?>(
        (failure) => failure as AuthFailure,
        (_) => null,
      );
      expect(failure?.code, 'otp_expired');
    });

    test('maps CacheException to UnknownFailure', () async {
      when(
        () => local.isLanguageChosen(),
      ).thenThrow(const CacheException('prefs failed'));

      final result = await repository.getAppStartState();

      final failure = result.fold<Failure?>((failure) => failure, (_) => null);
      expect(failure, isA<UnknownFailure>());
    });
  });

  group('saveLanguageChosen', () {
    test('returns unit when local write succeeds', () async {
      when(() => local.setLanguageChosen()).thenAnswer((_) async {});

      final result = await repository.saveLanguageChosen();

      expect(result.isRight(), isTrue);
      verify(() => local.setLanguageChosen()).called(1);
    });

    test('maps local write failure to Left', () async {
      when(
        () => local.setLanguageChosen(),
      ).thenThrow(const CacheException('write failed'));

      final result = await repository.saveLanguageChosen();

      final failure = result.fold<Failure?>((failure) => failure, (_) => null);
      expect(failure, isA<UnknownFailure>());
    });
  });

  group('saveOnboardingSeen', () {
    test('returns unit when local write succeeds', () async {
      when(() => local.setOnboardingSeen()).thenAnswer((_) async {});

      final result = await repository.saveOnboardingSeen();

      expect(result.isRight(), isTrue);
      verify(() => local.setOnboardingSeen()).called(1);
    });

    test('maps local write failure to Left', () async {
      when(
        () => local.setOnboardingSeen(),
      ).thenThrow(const CacheException('write failed'));

      final result = await repository.saveOnboardingSeen();

      final failure = result.fold<Failure?>((failure) => failure, (_) => null);
      expect(failure, isA<UnknownFailure>());
    });
  });
}
