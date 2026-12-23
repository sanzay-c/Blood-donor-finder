import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/history/domain/repositories/history_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@injectable
class MarkDonated implements UseCase<Unit, String> {
  const MarkDonated(this._repository);

  final HistoryRepository _repository;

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
    return _repository.markDonated(id);
  }
}
