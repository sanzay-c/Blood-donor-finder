import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/notifications/domain/entities/notification_permission.dart';
import 'package:blood_donor_finder/features/notifications/domain/repositories/notification_repositories.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetNotificationPermission
    implements UseCase<NotificationPermissionStatus, NoParams> {
  const GetNotificationPermission(this._repository);

  final NotificationPermissionRepository _repository;

  @override
  Future<Either<Failure, NotificationPermissionStatus>> call(NoParams params) {
    return _repository.checkPermission();
  }
}

@injectable
class RequestNotificationPermission
    implements UseCase<NotificationPermissionStatus, NoParams> {
  const RequestNotificationPermission(this._repository);

  final NotificationPermissionRepository _repository;

  @override
  Future<Either<Failure, NotificationPermissionStatus>> call(NoParams params) {
    return _repository.requestPermission();
  }
}

@injectable
class OpenNotificationSettings implements UseCase<Unit, NoParams> {
  const OpenNotificationSettings(this._repository);

  final NotificationPermissionRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) {
    return _repository.openSettings();
  }
}
