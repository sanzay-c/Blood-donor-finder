import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/safety/domain/repositories/safety_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@injectable
class UnblockUser implements UseCase<Unit, String> {
  const UnblockUser(this._repository);

  final SafetyRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String blockedId) {
    final trimmed = blockedId.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Left(
          ValidationFailure('Blocked user is unavailable', 'not_allowed'),
        ),
      );
    }
    return _repository.unblockUser(trimmed);
  }
}
