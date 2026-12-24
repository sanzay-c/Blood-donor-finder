import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/notifications/data/datasources/push_token_local_data_source.dart';
import 'package:blood_donor_finder/features/notifications/data/datasources/push_token_remote_data_source.dart';
import 'package:blood_donor_finder/features/notifications/domain/repositories/notification_repositories.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: PushTokenRepository)
class PushTokenRepositoryImpl implements PushTokenRepository {
  const PushTokenRepositoryImpl(this._local, this._remote);

  final PushTokenLocalDataSource _local;
  final PushTokenRemoteDataSource _remote;

  @override
  Future<Either<Failure, Unit>> unregisterCurrentDevice() async {
    try {
      final token = await _local.readToken();
      final cleaned = token?.trim() ?? '';
      if (cleaned.isEmpty) {
        return const Right(unit);
      }
      await _remote.unregisterToken(cleaned);
      return const Right(unit);
    } on AppException catch (e) {
      return Left(_map(e));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteLocalToken() async {
    try {
      await _local.deleteToken();
      return const Right(unit);
    } on CacheException catch (e) {
      return Left(UnknownFailure(e.message));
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
