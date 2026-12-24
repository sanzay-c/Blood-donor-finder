import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/notifications/domain/entities/notification_permission.dart';
import 'package:blood_donor_finder/features/notifications/domain/repositories/notification_repositories.dart';
import 'package:blood_donor_finder/features/notifications/domain/usecases/notification_permission_usecases.dart';
import 'package:blood_donor_finder/features/notifications/domain/usecases/push_token_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockNotificationPermissionRepository extends Mock
    implements NotificationPermissionRepository {}

class MockPushTokenRepository extends Mock implements PushTokenRepository {}

void main() {
  late MockNotificationPermissionRepository permissionRepository;
  late MockPushTokenRepository pushTokenRepository;

  setUp(() {
    permissionRepository = MockNotificationPermissionRepository();
    pushTokenRepository = MockPushTokenRepository();
  });

  test('notification permission use cases delegate to the repository', () async {
    when(
      () => permissionRepository.checkPermission(),
    ).thenAnswer((_) async => const Right(NotificationPermissionStatus.denied));
    when(
      () => permissionRepository.requestPermission(),
    ).thenAnswer((_) async => const Right(NotificationPermissionStatus.granted));
    when(
      () => permissionRepository.openSettings(),
    ).thenAnswer((_) async => const Right(unit));

    expect(
      await GetNotificationPermission(permissionRepository)(const NoParams()),
      const Right<Failure, NotificationPermissionStatus>(
        NotificationPermissionStatus.denied,
      ),
    );
    expect(
      await RequestNotificationPermission(permissionRepository)(
        const NoParams(),
      ),
      const Right<Failure, NotificationPermissionStatus>(
        NotificationPermissionStatus.granted,
      ),
    );
    expect(
      await OpenNotificationSettings(permissionRepository)(const NoParams()),
      const Right<Failure, Unit>(unit),
    );
  });

  test('notification permission use cases preserve failures', () async {
    when(
      () => permissionRepository.checkPermission(),
    ).thenAnswer((_) async => const Left(UnknownFailure()));
    when(
      () => permissionRepository.requestPermission(),
    ).thenAnswer((_) async => const Left(UnknownFailure()));
    when(
      () => permissionRepository.openSettings(),
    ).thenAnswer((_) async => const Left(ServerFailure(code: 'denied')));

    expect(
      await GetNotificationPermission(permissionRepository)(const NoParams()),
      const Left<Failure, NotificationPermissionStatus>(UnknownFailure()),
    );
    expect(
      await RequestNotificationPermission(permissionRepository)(
        const NoParams(),
      ),
      const Left<Failure, NotificationPermissionStatus>(UnknownFailure()),
    );
    expect(
      await OpenNotificationSettings(permissionRepository)(const NoParams()),
      const Left<Failure, Unit>(ServerFailure(code: 'denied')),
    );
  });

  test('push token use cases delegate to the repository', () async {
    when(
      () => pushTokenRepository.unregisterCurrentDevice(),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => pushTokenRepository.deleteLocalToken(),
    ).thenAnswer((_) async => const Right(unit));

    expect(
      await UnregisterPushToken(pushTokenRepository)(const NoParams()),
      const Right<Failure, Unit>(unit),
    );
    expect(
      await DeleteLocalPushToken(pushTokenRepository)(const NoParams()),
      const Right<Failure, Unit>(unit),
    );
  });
}
