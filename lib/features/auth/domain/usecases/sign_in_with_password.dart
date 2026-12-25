import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/app_user.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

class SignInWithPasswordParams extends Equatable {
  const SignInWithPasswordParams({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

@injectable
class SignInWithPassword implements UseCase<AppUser, SignInWithPasswordParams> {
  const SignInWithPassword(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, AppUser>> call(SignInWithPasswordParams params) {
    return _repository.signInWithPassword(
      email: params.email,
      password: params.password,
    );
  }
}
