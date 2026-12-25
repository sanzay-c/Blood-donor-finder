import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/app_user.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Repository implementation mapping auth exceptions to [Failure] values.
@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  Future<Either<Failure, Unit>> sendEmailOtp(
    String email, {
    bool shouldCreateUser = true,
  }) {
    return _runUnit(
      () => _remote.sendEmailOtp(email, shouldCreateUser: shouldCreateUser),
    );
  }

  @override
  Future<Either<Failure, AppUser>> signInWithPassword({
    required String email,
    required String password,
  }) {
    return _run(
      () => _remote.signInWithPassword(email: email, password: password),
    );
  }

  @override
  Future<Either<Failure, Unit>> updatePassword(String password) {
    return _runUnit(() => _remote.updatePassword(password));
  }

  @override
  Future<Either<Failure, AppUser>> verifyEmailOtp({
    required String email,
    required String token,
  }) {
    return _run(() => _remote.verifyEmailOtp(email: email, token: token));
  }

  @override
  Future<Either<Failure, Unit>> signOut() {
    return _runUnit(_remote.signOut);
  }

  @override
  Stream<AppUser?> watchAuthState() => _remote.watchAuthState();

  @override
  Future<Either<Failure, AppUser?>> currentUser() async {
    try {
      return Right(_remote.currentUser());
    } on AppException catch (e) {
      return Left(_mapException(e));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  Future<Either<Failure, Unit>> _runUnit(Future<void> Function() action) async {
    try {
      await action();
      return const Right(unit);
    } on AppException catch (e) {
      return Left(_mapException(e));
    } catch (_) {
      return const Left(UnknownFailure());
    }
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
