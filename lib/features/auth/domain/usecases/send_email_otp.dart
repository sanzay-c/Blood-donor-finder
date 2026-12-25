import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/auth/domain/repositories/auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Parameters for [SendEmailOtp].
class SendEmailOtpParams extends Equatable {
  const SendEmailOtpParams({required this.email, this.shouldCreateUser = true});

  final String email;
  final bool shouldCreateUser;

  @override
  List<Object?> get props => [email, shouldCreateUser];
}

/// Sends a 6-digit OTP to the normalized email address.
@injectable
class SendEmailOtp implements UseCase<Unit, SendEmailOtpParams> {
  const SendEmailOtp(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SendEmailOtpParams params) {
    return _repository.sendEmailOtp(
      params.email,
      shouldCreateUser: params.shouldCreateUser,
    );
  }
}
