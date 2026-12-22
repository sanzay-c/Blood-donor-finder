import 'dart:async';

import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/matching/data/datasources/matching_remote_data_source.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/search_progress.dart';
import 'package:blood_donor_finder/features/matching/domain/repositories/matching_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: MatchingRepository)
class MatchingRepositoryImpl implements MatchingRepository {
  const MatchingRepositoryImpl(this._remote);

  final MatchingRemoteDataSource _remote;

  @override
  Stream<Either<Failure, SearchProgress>> watchSearchProgress(
    String requestId,
  ) {
    return _remote
        .watchSearchProgress(requestId)
        .transform(
          StreamTransformer<
            SearchProgress,
            Either<Failure, SearchProgress>
          >.fromHandlers(
            handleData: (progress, sink) => sink.add(Right(progress)),
            handleError: (error, stackTrace, sink) {
              sink.add(Left(_mapException(error)));
            },
          ),
        );
  }

  @override
  Future<Either<Failure, Unit>> closeRequest(
    String requestId, {
    required String status,
  }) async {
    try {
      await _remote.closeRequest(requestId, status: status);
      return const Right(unit);
    } on AppException catch (e) {
      return Left(_mapException(e));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  Failure _mapException(Object error) {
    if (error is! AppException) {
      return UnknownFailure(error.toString());
    }
    return switch (error) {
      NetworkException() => NetworkFailure(error.message),
      AuthException() => AuthFailure(error.message, error.code),
      ValidationException() => ValidationFailure(error.message),
      ServerException() => ServerFailure(
        code: error.code,
        message: error.message,
      ),
      CacheException() => UnknownFailure(error.message),
    };
  }
}
