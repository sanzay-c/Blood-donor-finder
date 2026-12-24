import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/safety/data/datasources/safety_remote_data_source.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/blocked_user.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/report_reason.dart';
import 'package:blood_donor_finder/features/safety/domain/repositories/safety_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: SafetyRepository)
class SafetyRepositoryImpl implements SafetyRepository {
  const SafetyRepositoryImpl(this._remote);

  final SafetyRemoteDataSource _remote;

  @override
  Future<Either<Failure, Unit>> reportMatch({
    required String matchId,
    required ReportReason reason,
    String? details,
    required bool block,
  }) async {
    try {
      await _remote.reportMatch(
        matchId: matchId,
        reason: reason.code,
        details: details,
        block: block,
      );
      return const Right(unit);
    } on AppException catch (e) {
      return Left(_mapException(e));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> blockUserForMatch(String matchId) async {
    try {
      await _remote.blockUserForMatch(matchId);
      return const Right(unit);
    } on AppException catch (e) {
      return Left(_mapException(e));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, List<BlockedUser>>> listMyBlocks() async {
    try {
      final users = await _remote.listMyBlocks();
      return Right(List<BlockedUser>.unmodifiable(users));
    } on AppException catch (e) {
      return Left(_mapException(e));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> unblockUser(String blockedId) async {
    try {
      await _remote.unblockUser(blockedId);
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
