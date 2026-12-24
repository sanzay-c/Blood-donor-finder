import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/settings/domain/repositories/settings_repositories.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@injectable
class ClearUserLocalData implements UseCase<Unit, NoParams> {
  const ClearUserLocalData(this._repository);

  final UserLocalDataRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) {
    return _repository.clearUserLocalData();
  }
}
