import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/notifications/data/datasources/notification_permission_data_source.dart';
import 'package:blood_donor_finder/features/notifications/data/datasources/push_token_local_data_source.dart';
import 'package:blood_donor_finder/features/notifications/data/datasources/push_token_remote_data_source.dart';
import 'package:blood_donor_finder/features/notifications/data/repositories/notification_permission_repository_impl.dart';
import 'package:blood_donor_finder/features/notifications/data/repositories/push_token_repository_impl.dart';
import 'package:blood_donor_finder/features/notifications/domain/entities/notification_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockNotificationPermissionDataSource extends Mock
    implements NotificationPermissionDataSource {}

class MockPushTokenLocalDataSource extends Mock
    implements PushTokenLocalDataSource {}

class MockPushTokenRemoteDataSource extends Mock
    implements PushTokenRemoteDataSource {}

void main() {
  late MockNotificationPermissionDataSource permissionDataSource;
  late MockPushTokenLocalDataSource localDataSource;
  late MockPushTokenRemoteDataSource remoteDataSource;

  setUp(() {
    permissionDataSource = MockNotificationPermissionDataSource();
    localDataSource = MockPushTokenLocalDataSource();
    remoteDataSource = MockPushTokenRemoteDataSource();
  });

  group('NotificationPermissionRepositoryImpl', () {
    test('maps permission checks and requests', () async {
      when(
        () => permissionDataSource.checkPermission(),
      ).thenAnswer((_) async => NotificationPermissionStatus.denied);
      when(
        () => permissionDataSource.requestPermission(),
      ).thenAnswer((_) async => NotificationPermissionStatus.granted);
      when(() => permissionDataSource.openSettings()).thenAnswer((_) async {});

      final repository = NotificationPermissionRepositoryImpl(
        permissionDataSource,
      );

      expect(
        await repository.checkPermission(),
        const Right<Failure, NotificationPermissionStatus>(
          NotificationPermissionStatus.denied,
        ),
      );
      expect(
        await repository.requestPermission(),
        const Right<Failure, NotificationPermissionStatus>(
          NotificationPermissionStatus.granted,
        ),
      );
      expect(await repository.openSettings(), const Right<Failure, Unit>(unit));
    });

    test('maps data source exceptions to failures', () async {
      when(
        () => permissionDataSource.checkPermission(),
      ).thenThrow(const ServerException(code: 'permission'));
      when(
        () => permissionDataSource.requestPermission(),
      ).thenThrow(Exception('boom'));
      when(
        () => permissionDataSource.openSettings(),
      ).thenThrow(const NetworkException('offline'));

      final repository = NotificationPermissionRepositoryImpl(
        permissionDataSource,
      );

      expect(
        await repository.checkPermission(),
        const Left<Failure, NotificationPermissionStatus>(
          ServerFailure(code: 'permission'),
        ),
      );
      expect(
        await repository.requestPermission(),
        const Left<Failure, NotificationPermissionStatus>(UnknownFailure()),
      );
      expect(
        await repository.openSettings(),
        const Left<Failure, Unit>(NetworkFailure('offline')),
      );
    });
  });

  group('PushTokenRepositoryImpl', () {
    late PushTokenRepositoryImpl repository;

    setUp(() {
      repository = PushTokenRepositoryImpl(localDataSource, remoteDataSource);
    });

    test('does nothing when no local token is stored', () async {
      when(() => localDataSource.readToken()).thenAnswer((_) async => '  ');

      expect(
        await repository.unregisterCurrentDevice(),
        const Right<Failure, Unit>(unit),
      );
      verifyNever(() => remoteDataSource.unregisterToken(any()));
    });

    test('unregisters the trimmed current token', () async {
      when(
        () => localDataSource.readToken(),
      ).thenAnswer((_) async => ' token-1 ');
      when(
        () => remoteDataSource.unregisterToken('token-1'),
      ).thenAnswer((_) async {});

      expect(
        await repository.unregisterCurrentDevice(),
        const Right<Failure, Unit>(unit),
      );
      verify(() => remoteDataSource.unregisterToken('token-1')).called(1);
    });

    test('maps remote unregister failures', () async {
      when(
        () => localDataSource.readToken(),
      ).thenAnswer((_) async => 'token-1');
      when(() => remoteDataSource.unregisterToken('token-1')).thenThrow(
        const ServerException(code: 'push_unregister_failed'),
      );

      expect(
        await repository.unregisterCurrentDevice(),
        const Left<Failure, Unit>(
          ServerFailure(code: 'push_unregister_failed'),
        ),
      );
    });

    test('deletes local token and maps failures', () async {
      when(() => localDataSource.deleteToken()).thenAnswer((_) async {});
      expect(
        await repository.deleteLocalToken(),
        const Right<Failure, Unit>(unit),
      );

      when(
        () => localDataSource.deleteToken(),
      ).thenThrow(const CacheException('failed'));
      expect(
        await repository.deleteLocalToken(),
        const Left<Failure, Unit>(UnknownFailure('failed')),
      );
    });
  });
}
