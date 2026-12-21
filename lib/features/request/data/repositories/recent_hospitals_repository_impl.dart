import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/request/data/datasources/recent_hospitals_local_data_source.dart';
import 'package:blood_donor_finder/features/request/domain/repositories/request_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: RecentHospitalsRepository)
class RecentHospitalsRepositoryImpl implements RecentHospitalsRepository {
  const RecentHospitalsRepositoryImpl(this._local);

  final RecentHospitalsLocalDataSource _local;

  @override
  Future<Either<Failure, List<String>>> getRecentHospitals() async {
    try {
      return Right(await _local.getRecentHospitals());
    } on AppException catch (e) {
      return Left(_mapException(e));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> saveRecentHospital(String name) async {
    try {
      await _local.saveRecentHospital(name);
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
