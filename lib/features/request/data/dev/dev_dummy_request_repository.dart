import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/request/data/dev/dev_dummy_request_store.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_detail.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_filter.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_page_result.dart';
import 'package:blood_donor_finder/features/request/domain/repositories/request_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Dev-only request repository that stores created requests in memory.
class DevDummyRequestRepository implements RequestRepository {
  DevDummyRequestRepository(this._store);

  final DevDummyRequestStore _store;

  @override
  Future<Either<Failure, String>> createBloodRequest(
    NewRequestDraft draft,
  ) async {
    return Right(_store.add(draft));
  }

  @override
  Future<Either<Failure, RequestPageResult>> getMyRequests({
    required RequestFilter filter,
    required int page,
  }) async {
    return Right(_store.myRequests(filter: filter, page: page));
  }

  @override
  Future<Either<Failure, RequestDetail>> getRequestDetail(
    String requestId,
  ) async {
    final detail = _store.detailFor(requestId);
    if (detail == null) {
      return const Left<Failure, RequestDetail>(
        ServerFailure(code: BackendErrorCode.requestNotFound),
      );
    }
    return Right(detail);
  }
}
