import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/admin/domain/repositories/admin_auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class VerifyAdminEmailOtpParams extends Equatable {
  const VerifyAdminEmailOtpParams({required this.email, required this.token});

  final String email;
  final String token;

  @override
  List<Object?> get props => [email, token];
}

class VerifyAdminEmailOtp implements UseCase<Unit, VerifyAdminEmailOtpParams> {
  const VerifyAdminEmailOtp(this._repository);

  final AdminAuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(VerifyAdminEmailOtpParams params) {
    return _repository.verifyEmailOtp(email: params.email, token: params.token);
  }
}
