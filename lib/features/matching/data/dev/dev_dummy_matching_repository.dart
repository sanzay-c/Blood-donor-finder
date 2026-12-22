import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/search_progress.dart';
import 'package:blood_donor_finder/features/matching/domain/repositories/matching_repository.dart';
import 'package:blood_donor_finder/features/request/data/dev/dev_dummy_request_store.dart';
import 'package:fpdart/fpdart.dart';

/// Dev-only matching repository backed by the shared in-memory request store.
class DevDummyMatchingRepository implements MatchingRepository {
  const DevDummyMatchingRepository(this._store);

  final DevDummyRequestStore _store;

  @override
  Stream<Either<Failure, SearchProgress>> watchSearchProgress(
    String requestId,
  ) {
    return _store.watchProgress(requestId).map(Right.new);
  }

  @override
  Future<Either<Failure, Unit>> closeRequest(
    String requestId, {
    required String status,
  }) async {
    final parsed = RequestStatus.tryParse(status);
    if (parsed != RequestStatus.cancelled &&
        parsed != RequestStatus.fulfilled) {
      return const Left(ServerFailure(code: BackendErrorCode.requestClosed));
    }
    return _store.closeProgress(requestId, status: parsed!)
        ? const Right(unit)
        : const Left(ServerFailure(code: BackendErrorCode.notAllowed));
  }
}
