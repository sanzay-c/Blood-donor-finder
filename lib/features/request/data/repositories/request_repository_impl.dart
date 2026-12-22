import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/request/data/datasources/request_remote_data_source.dart';
import 'package:blood_donor_finder/features/request/data/models/create_request_rpc_params.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_detail.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_filter.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_page_result.dart';
import 'package:blood_donor_finder/features/request/domain/repositories/request_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: RequestRepository)
class RequestRepositoryImpl implements RequestRepository {
  const RequestRepositoryImpl(this._remote);

  final RequestRemoteDataSource _remote;

  @override
  Future<Either<Failure, String>> createBloodRequest(
    NewRequestDraft draft,
  ) async {
    try {
      final params = CreateRequestRpcParams.fromDraft(draft);
      return Right(await _remote.createBloodRequest(params));
    } on AppException catch (e) {
      return Left(_mapException(e));
    } on FormatException catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, RequestPageResult>> getMyRequests({
    required RequestFilter filter,
    required int page,
  }) async {
    try {
      return Right(await _remote.getMyRequests(filter: filter, page: page));
    } on AppException catch (e) {
      return Left(_mapException(e));
    } on FormatException catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, RequestDetail>> getRequestDetail(
    String requestId,
  ) async {
    try {
      return Right(await _remote.getRequestDetail(requestId));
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
