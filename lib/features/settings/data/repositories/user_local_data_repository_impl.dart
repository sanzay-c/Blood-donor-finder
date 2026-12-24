import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/settings/data/datasources/user_local_data_local_data_source.dart';
import 'package:blood_donor_finder/features/settings/domain/repositories/settings_repositories.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: UserLocalDataRepository)
class UserLocalDataRepositoryImpl implements UserLocalDataRepository {
  const UserLocalDataRepositoryImpl(this._dataSource);

  final UserLocalDataDataSource _dataSource;

  @override
  Future<Either<Failure, Unit>> clearUserLocalData() async {
    try {
      await _dataSource.clearUserLocalData();
      return const Right(unit);
    } on CacheException catch (e) {
      return Left(UnknownFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }
}
