import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/splash/data/datasources/app_start_local_datasource.dart';
import 'package:blood_donor_finder/features/splash/data/datasources/auth_session_datasource.dart';
import 'package:blood_donor_finder/features/splash/domain/entities/app_start_state.dart';
import 'package:blood_donor_finder/features/splash/domain/repositories/app_start_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Repository implementation that combines local flags and auth session state.
@LazySingleton(as: AppStartRepository)
class AppStartRepositoryImpl implements AppStartRepository {
  const AppStartRepositoryImpl(this._local, this._auth);

  final AppStartLocalDataSource _local;
  final AuthSessionDataSource _auth;

  @override
  Future<Either<Failure, AppStartState>> getAppStartState() async {
    try {
      final languageChosen = await _local.isLanguageChosen();
      final onboardingSeen = await _local.isOnboardingSeen();
      final hasSession = await _auth.hasActiveSession();
      return Right(
        AppStartState(
          languageChosen: languageChosen,
          onboardingSeen: onboardingSeen,
          hasSession: hasSession,
        ),
      );
    } on AppException catch (e) {
      return Left(_mapException(e));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> saveLanguageChosen() {
    return _runLocalWrite(_local.setLanguageChosen);
  }

  @override
  Future<Either<Failure, Unit>> saveOnboardingSeen() {
    return _runLocalWrite(_local.setOnboardingSeen);
  }

  Future<Either<Failure, Unit>> _runLocalWrite(
    Future<void> Function() write,
  ) async {
    try {
      await write();
      return const Right(unit);
    } on AppException catch (e) {
      return Left(_mapException(e));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  Failure _mapException(AppException exception) {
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
