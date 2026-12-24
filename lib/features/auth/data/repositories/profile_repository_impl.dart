import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/auth/data/datasources/profile_remote_data_source.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/profile_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Repository implementation mapping profile exceptions to [Failure] values.
@LazySingleton(as: ProfileRepository)
class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._remote);

  final ProfileRemoteDataSource _remote;

  @override
  Future<Either<Failure, Profile>> getMyProfile() {
    return _run(_remote.getMyProfile);
  }

  @override
  Future<Either<Failure, Profile>> saveMyProfile({
    required String fullName,
    required String phone,
  }) {
    return _run(() => _remote.saveMyProfile(fullName: fullName, phone: phone));
  }

  @override
  Future<Either<Failure, Profile>> updateMyName({required String fullName}) {
    return _run(() => _remote.updateMyName(fullName: fullName));
  }

  @override
  Future<Either<Failure, Profile>> updateMyPhone({required String phone}) {
    return _run(() => _remote.updateMyPhone(phone: phone));
  }

  @override
  Future<Either<Failure, Profile>> updatePushPreferences({
    required bool pushRequests,
    required bool pushUpdates,
  }) {
    return _run(
      () => _remote.updatePushPreferences(
        pushRequests: pushRequests,
        pushUpdates: pushUpdates,
      ),
    );
  }

  @override
  Future<Either<Failure, Profile>> updatePreferredLocale({
    required String locale,
  }) {
    return _run(() => _remote.updatePreferredLocale(locale: locale));
  }

  Future<Either<Failure, Profile>> _run(
    Future<Profile> Function() action,
  ) async {
    try {
      return Right(await action());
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
