import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/admin/data/datasources/admin_auth_remote_data_source.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_access.dart';
import 'package:blood_donor_finder/features/admin/domain/repositories/admin_auth_repository.dart';
import 'package:fpdart/fpdart.dart';

class AdminAuthRepositoryImpl implements AdminAuthRepository {
  const AdminAuthRepositoryImpl(this._remote);

  final AdminAuthRemoteDataSource _remote;

  @override
  Future<Either<Failure, AdminSessionCheck>> checkSession() {
    return _run(_remote.checkSession);
  }

  @override
  Future<Either<Failure, Unit>> sendEmailOtp(String email) {
    return _runUnit(() => _remote.sendEmailOtp(email));
  }

  @override
  Future<Either<Failure, Unit>> verifyEmailOtp({
    required String email,
    required String token,
  }) {
    return _runUnit(() => _remote.verifyEmailOtp(email: email, token: token));
  }

  @override
  Future<Either<Failure, AdminMfaEnrollment>> enrollTotp() {
    return _run(_remote.enrollTotp);
  }

  @override
  Future<Either<Failure, Unit>> verifyTotp({
    required String factorId,
    required String code,
  }) {
    return _runUnit(() => _remote.verifyTotp(factorId: factorId, code: code));
  }

  @override
  Future<Either<Failure, Unit>> signOut() {
    return _runUnit(_remote.signOut);
  }

  Future<Either<Failure, T>> _run<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on AppException catch (e) {
      return Left(_mapException(e));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  Future<Either<Failure, Unit>> _runUnit(Future<void> Function() action) async {
    return _run(() async {
      await action();
      return unit;
    });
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
