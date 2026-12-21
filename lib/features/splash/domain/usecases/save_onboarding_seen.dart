import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/splash/domain/repositories/app_start_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Marks that the user has completed or skipped the onboarding slides.
@injectable
class SaveOnboardingSeen implements UseCase<Unit, NoParams> {
  const SaveOnboardingSeen(this._repository);

  final AppStartRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) {
    return _repository.saveOnboardingSeen();
  }
}
