import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/app_user.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Parameters for [VerifyEmailOtp].
class VerifyEmailOtpParams extends Equatable {
  const VerifyEmailOtpParams({required this.email, required this.token});

  final String email;
  final String token;

  @override
  List<Object?> get props => [email, token];
}

/// Verifies an email OTP and starts the user session.
@injectable
class VerifyEmailOtp implements UseCase<AppUser, VerifyEmailOtpParams> {
  const VerifyEmailOtp(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, AppUser>> call(VerifyEmailOtpParams params) {
    return _repository.verifyEmailOtp(email: params.email, token: params.token);
  }
}
