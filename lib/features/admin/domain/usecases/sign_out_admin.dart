import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/admin/domain/repositories/admin_auth_repository.dart';
import 'package:fpdart/fpdart.dart';

class SignOutAdmin implements UseCase<Unit, NoParams> {
  const SignOutAdmin(this._repository);

  final AdminAuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) {
    return _repository.signOut();
  }
}
