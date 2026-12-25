import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

class UpdatePasswordParams extends Equatable {
  const UpdatePasswordParams({required this.password});

  final String password;

  @override
  List<Object?> get props => [password];
}

@injectable
class UpdatePassword implements UseCase<Unit, UpdatePasswordParams> {
  const UpdatePassword(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(UpdatePasswordParams params) {
    return _repository.updatePassword(params.password);
  }
}
