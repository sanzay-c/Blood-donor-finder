import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/settings/data/datasources/account_deleted_notice_local_data_source.dart';
import 'package:blood_donor_finder/features/settings/domain/repositories/settings_repositories.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AccountDeletedNoticeRepository)
class AccountDeletedNoticeRepositoryImpl
    implements AccountDeletedNoticeRepository {
  const AccountDeletedNoticeRepositoryImpl(this._dataSource);

  final AccountDeletedNoticeLocalDataSource _dataSource;

  @override
  Future<Either<Failure, Unit>> markAccountDeleted() async {
    try {
      await _dataSource.markDeleted();
      return const Right(unit);
    } on CacheException catch (e) {
      return Left(UnknownFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> consumeAccountDeleted() async {
    try {
      return Right(await _dataSource.consumeDeleted());
    } on CacheException catch (e) {
      return Left(UnknownFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }
}
