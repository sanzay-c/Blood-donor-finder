import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/home/domain/entities/my_open_request.dart';
import 'package:blood_donor_finder/features/home/domain/repositories/home_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Loads the signed-in user's own open requests (newest first, max 3).
@injectable
class GetMyOpenRequests
    implements UseCase<List<MyOpenRequest>, NoParams> {
  const GetMyOpenRequests(this._repository);

  final HomeRepository _repository;

  @override
  Future<Either<Failure, List<MyOpenRequest>>> call(NoParams params) {
    return _repository.getMyOpenRequests();
  }
}
