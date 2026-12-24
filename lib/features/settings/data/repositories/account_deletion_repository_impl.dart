import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/settings/data/datasources/account_deletion_remote_data_source.dart';
import 'package:blood_donor_finder/features/settings/domain/repositories/settings_repositories.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AccountDeletionRepository)
class AccountDeletionRepositoryImpl implements AccountDeletionRepository {
  const AccountDeletionRepositoryImpl(this._remote);

  final AccountDeletionRemoteDataSource _remote;

  @override
  Future<Either<Failure, Unit>> deleteAccount() async {
    try {
      await _remote.deleteAccount();
      return const Right(unit);
    } on AppException catch (e) {
      return Left(
        switch (e) {
          NetworkException() => NetworkFailure(e.message),
          AuthException() => AuthFailure(e.message, e.code),
          ValidationException() => ValidationFailure(e.message),
          ServerException() => ServerFailure(
            code: e.code,
            message: e.message,
          ),
          CacheException() => UnknownFailure(e.message),
        },
      );
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }
}
