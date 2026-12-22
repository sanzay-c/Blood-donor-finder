import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/incoming/domain/repositories/incoming_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

class RespondToRequestParams extends Equatable {
  const RespondToRequestParams({required this.matchId, required this.accept});

  final String matchId;
  final bool accept;

  @override
  List<Object?> get props => [matchId, accept];
}

/// Accepts or declines a pending incoming match.
@injectable
class RespondToRequest implements UseCase<Unit, RespondToRequestParams> {
  const RespondToRequest(this._repository);

  final IncomingRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(RespondToRequestParams params) {
    final id = params.matchId.trim();
    if (id.isEmpty) {
      return Future.value(
        const Left<Failure, Unit>(
          ServerFailure(
            code: BackendErrorCode.matchNotFound,
            message: 'Match not found',
          ),
        ),
      );
    }
    return _repository.respondToRequest(matchId: id, accept: params.accept);
  }
}
