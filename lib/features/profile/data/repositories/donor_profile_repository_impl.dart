import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/profile/data/datasources/donor_profile_remote_data_source.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile_input.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/donor_profile_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Repository mapping donor profile exceptions to [Failure] values.
@LazySingleton(as: DonorProfileRepository)
class DonorProfileRepositoryImpl implements DonorProfileRepository {
  const DonorProfileRepositoryImpl(this._remote);

  final DonorProfileRemoteDataSource _remote;

  @override
  Future<Either<Failure, DonorProfile?>> getMyDonorProfile() {
    return _run(_remote.getMyDonorProfile);
  }

  @override
  Future<Either<Failure, DonorProfile>> saveDonorProfile(
    DonorProfileInput input,
  ) {
    return _run(() => _remote.saveDonorProfile(input));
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
