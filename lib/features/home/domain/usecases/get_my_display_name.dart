import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/home/domain/repositories/home_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Loads the signed-in user's full name from their own `profiles` row.
@injectable
class GetMyDisplayName implements UseCase<String, NoParams> {
  const GetMyDisplayName(this._repository);

  final HomeRepository _repository;

  @override
  Future<Either<Failure, String>> call(NoParams params) {
    return _repository.getMyDisplayName();
  }
}
