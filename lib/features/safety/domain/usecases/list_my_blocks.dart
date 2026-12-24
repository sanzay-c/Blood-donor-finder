import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/blocked_user.dart';
import 'package:blood_donor_finder/features/safety/domain/repositories/safety_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@injectable
class ListMyBlocks implements UseCase<List<BlockedUser>, NoParams> {
  const ListMyBlocks(this._repository);

  final SafetyRepository _repository;

  @override
  Future<Either<Failure, List<BlockedUser>>> call(NoParams params) {
    return _repository.listMyBlocks();
  }
}
