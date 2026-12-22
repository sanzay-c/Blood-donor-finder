import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/matching/domain/repositories/matching_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Cancels or fulfills the signed-in user's own open request via the RPC.
@injectable
class CloseRequest {
  const CloseRequest(this._repository);

  final MatchingRepository _repository;

  Future<Either<Failure, Unit>> call(
    String requestId, {
    RequestStatus status = RequestStatus.cancelled,
  }) {
    if (status != RequestStatus.cancelled &&
        status != RequestStatus.fulfilled) {
      return Future.value(
        const Left<Failure, Unit>(
          ValidationFailure(
            'Invalid close status',
            BackendErrorCode.invalidStatus,
          ),
        ),
      );
    }
    return _repository.closeRequest(requestId.trim(), status: status.value);
  }
}
