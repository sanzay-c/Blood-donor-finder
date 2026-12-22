import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/incoming/domain/repositories/incoming_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Withdraws an accepted donor match ("I can't donate anymore").
@injectable
class WithdrawAcceptance implements UseCase<Unit, String> {
  const WithdrawAcceptance(this._repository);

  final IncomingRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String matchId) {
    final id = matchId.trim();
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
    return _repository.withdrawAcceptance(id);
  }
}
