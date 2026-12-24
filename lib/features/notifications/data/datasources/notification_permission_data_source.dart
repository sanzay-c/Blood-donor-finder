import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/features/notifications/domain/constants/notification_constants.dart';
import 'package:blood_donor_finder/features/notifications/domain/entities/notification_permission.dart';
import 'package:injectable/injectable.dart';
import 'package:permission_handler/permission_handler.dart';

abstract interface class NotificationPermissionDataSource {
  Future<NotificationPermissionStatus> checkPermission();

  Future<NotificationPermissionStatus> requestPermission();

  Future<void> openSettings();
}

@LazySingleton(as: NotificationPermissionDataSource)
class PermissionHandlerNotificationPermissionDataSource
    implements NotificationPermissionDataSource {
  const PermissionHandlerNotificationPermissionDataSource();

  @override
  Future<NotificationPermissionStatus> checkPermission() async {
    try {
      return _map(await Permission.notification.status);
    } catch (_) {
      throw const ServerException(
        code: NotificationConstants.permissionErrorCode,
        message: 'Could not check notification permission',
      );
    }
  }

  @override
  Future<NotificationPermissionStatus> requestPermission() async {
    try {
      return _map(await Permission.notification.request());
    } catch (_) {
      throw const ServerException(
        code: NotificationConstants.permissionErrorCode,
        message: 'Could not request notification permission',
      );
    }
  }

  @override
  Future<void> openSettings() async {
    try {
      final opened = await openAppSettings();
      if (!opened) {
        throw const ServerException(
          code: NotificationConstants.permissionErrorCode,
          message: 'Could not open app settings',
        );
      }
    } on AppException {
      rethrow;
    } catch (_) {
      throw const ServerException(
        code: NotificationConstants.permissionErrorCode,
        message: 'Could not open app settings',
      );
    }
  }

  NotificationPermissionStatus _map(PermissionStatus status) {
    return switch (status) {
      PermissionStatus.granted => NotificationPermissionStatus.granted,
      PermissionStatus.denied => NotificationPermissionStatus.denied,
      PermissionStatus.permanentlyDenied =>
        NotificationPermissionStatus.permanentlyDenied,
      PermissionStatus.restricted => NotificationPermissionStatus.restricted,
      PermissionStatus.limited => NotificationPermissionStatus.limited,
      PermissionStatus.provisional =>
        NotificationPermissionStatus.provisional,
    };
  }
}
