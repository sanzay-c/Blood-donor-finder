import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_request.dart';
import 'package:blood_donor_finder/features/incoming/domain/repositories/incoming_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Loads a single incoming match by id for the signed-in donor.
@injectable
class GetIncomingRequest implements UseCase<IncomingRequest, String> {
  const GetIncomingRequest(this._repository);

  final IncomingRepository _repository;

  @override
  Future<Either<Failure, IncomingRequest>> call(String matchId) {
    final id = matchId.trim();
    if (id.isEmpty) {
      return Future.value(
        const Left<Failure, IncomingRequest>(
          ServerFailure(
            code: BackendErrorCode.matchNotFound,
            message: 'Match not found',
          ),
        ),
      );
    }
    return _repository.getIncomingRequest(id);
  }
}
