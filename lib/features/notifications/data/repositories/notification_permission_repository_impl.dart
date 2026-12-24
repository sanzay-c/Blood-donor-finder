import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/notifications/data/datasources/notification_permission_data_source.dart';
import 'package:blood_donor_finder/features/notifications/domain/entities/notification_permission.dart';
import 'package:blood_donor_finder/features/notifications/domain/repositories/notification_repositories.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: NotificationPermissionRepository)
class NotificationPermissionRepositoryImpl
    implements NotificationPermissionRepository {
  const NotificationPermissionRepositoryImpl(this._dataSource);

  final NotificationPermissionDataSource _dataSource;

  @override
  Future<Either<Failure, NotificationPermissionStatus>> checkPermission() {
    return _run(_dataSource.checkPermission);
  }

  @override
  Future<Either<Failure, NotificationPermissionStatus>> requestPermission() {
    return _run(_dataSource.requestPermission);
  }

  @override
  Future<Either<Failure, Unit>> openSettings() async {
    try {
      await _dataSource.openSettings();
      return const Right(unit);
    } on AppException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  Future<Either<Failure, NotificationPermissionStatus>> _run(
    Future<NotificationPermissionStatus> Function() action,
  ) async {
    try {
      return Right(await action());
    } on AppException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  Failure _map(AppException exception) {
    return switch (exception) {
      NetworkException() => NetworkFailure(exception.message),
      AuthException() => AuthFailure(exception.message, exception.code),
      ValidationException() => ValidationFailure(exception.message),
      ServerException() => ServerFailure(
        code: exception.code,
        message: exception.message,
      ),
      CacheException() => UnknownFailure(exception.message),
    };
  }
}
