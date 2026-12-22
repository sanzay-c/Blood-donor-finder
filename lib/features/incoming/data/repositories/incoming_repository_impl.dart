import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/incoming/data/datasources/incoming_remote_data_source.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/contact_info.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_filter.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_page_result.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_request.dart';
import 'package:blood_donor_finder/features/incoming/domain/repositories/incoming_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: IncomingRepository)
class IncomingRepositoryImpl implements IncomingRepository {
  const IncomingRepositoryImpl(this._remote);

  final IncomingRemoteDataSource _remote;

  @override
  Future<Either<Failure, IncomingPageResult>> listIncomingRequests({
    required IncomingFilter filter,
    required int limit,
    required int offset,
  }) async {
    try {
      return Right(
        await _remote.listIncomingRequests(
          filter: filter,
          limit: limit,
          offset: offset,
        ),
      );
    } on AppException catch (e) {
      return Left(_mapException(e));
    } on FormatException catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, IncomingRequest>> getIncomingRequest(
    String matchId,
  ) async {
    try {
      return Right(await _remote.getIncomingRequest(matchId));
    } on AppException catch (e) {
      return Left(_mapException(e));
    } on FormatException catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> respondToRequest({
    required String matchId,
    required bool accept,
  }) async {
    try {
      await _remote.respondToRequest(matchId: matchId, accept: accept);
      return const Right(unit);
    } on AppException catch (e) {
      return Left(_mapException(e));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> withdrawAcceptance(String matchId) async {
    try {
      await _remote.withdrawAcceptance(matchId);
      return const Right(unit);
    } on AppException catch (e) {
      return Left(_mapException(e));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, ContactInfo>> getContact(String matchId) async {
    try {
      return Right(await _remote.getContact(matchId));
    } on AppException catch (e) {
      return Left(_mapException(e));
    } on FormatException catch (e) {
      return Left(ValidationFailure(e.message));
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
