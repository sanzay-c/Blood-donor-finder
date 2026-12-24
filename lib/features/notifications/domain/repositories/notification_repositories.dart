import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/notifications/domain/entities/notification_permission.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class NotificationPermissionRepository {
  Future<Either<Failure, NotificationPermissionStatus>> checkPermission();

  Future<Either<Failure, NotificationPermissionStatus>> requestPermission();

  Future<Either<Failure, Unit>> openSettings();
}

abstract interface class PushTokenRepository {
  Future<Either<Failure, Unit>> unregisterCurrentDevice();

  Future<Either<Failure, Unit>> deleteLocalToken();
}
